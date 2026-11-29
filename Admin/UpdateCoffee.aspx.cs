using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web;
using System.Web.UI;

namespace TeaMart.Admin
{
    public partial class UpdateCoffee : System.Web.UI.Page
    {
        private const int MaxImageSizeBytes = 20 * 1024 * 1024; // 20 MB

        private string GetConnectionString()
        {
            ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            {
                return cs.ConnectionString;
            }

            return @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True;Connect Timeout=30";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                int id;
                if (int.TryParse(Request.QueryString["id"], out id) && id > 0)
                {
                    hfCoffeeID.Value = id.ToString(CultureInfo.InvariantCulture);
                    LoadCoffeeDetails(id);
                }
                else
                {
                    Response.Redirect("~/Admin/Coffee.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
        }

        private void LoadCoffeeDetails(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string ensureColSql = @"
                        IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                        END;";

                    using (SqlCommand schemaCmd = new SqlCommand(ensureColSql, con))
                    {
                        schemaCmd.ExecuteNonQuery();
                    }

                    const string query = "SELECT Name, Description, Price, New_Price, Quantity, ImageUrl FROM dbo.Coffee WHERE Id = @Id";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;

                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                txtName.Text = reader["Name"] != DBNull.Value ? reader["Name"].ToString().Trim() : string.Empty;
                                txtDescription.Text = reader["Description"] != DBNull.Value ? reader["Description"].ToString().Trim() : string.Empty;

                                decimal parsedPrice = 0m;
                                if (reader["Price"] != DBNull.Value)
                                {
                                    if (decimal.TryParse(reader["Price"].ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out parsedPrice))
                                    {
                                        txtPrice.Text = parsedPrice.ToString("0.##", CultureInfo.InvariantCulture);
                                    }
                                    else
                                    {
                                        txtPrice.Text = reader["Price"].ToString().Trim();
                                    }
                                }

                                int existingOffer = 0;
                                if (parsedPrice > 0m && reader["New_Price"] != DBNull.Value)
                                {
                                    decimal parsedNewPrice;
                                    if (decimal.TryParse(reader["New_Price"].ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out parsedNewPrice) &&
                                        parsedNewPrice > 0m && parsedNewPrice < parsedPrice)
                                    {
                                        decimal discount = parsedPrice - parsedNewPrice;
                                        existingOffer = (int)Math.Round((discount / parsedPrice) * 100m, MidpointRounding.AwayFromZero);
                                        if (existingOffer < 0) existingOffer = 0;
                                        if (existingOffer > 99) existingOffer = 99;
                                    }
                                }
                                txtOffer.Text = existingOffer.ToString(CultureInfo.InvariantCulture);

                                txtQty.Text = reader["Quantity"] != DBNull.Value ? reader["Quantity"].ToString().Trim() : "0";

                                string imgPath = reader["ImageUrl"] != DBNull.Value ? reader["ImageUrl"].ToString().Trim() : string.Empty;
                                hfOldImage.Value = imgPath;

                                if (!string.IsNullOrEmpty(imgPath))
                                {
                                    string resolved = imgPath.StartsWith("~/") || imgPath.StartsWith("/")
                                        ? ResolveUrl(imgPath)
                                        : ResolveUrl("~/images/" + imgPath);
                                    imgCurrent.ImageUrl = resolved;
                                    imgCurrent.Visible = true;
                                }
                                else
                                {
                                    imgCurrent.Visible = false;
                                }
                            }
                            else
                            {
                                ShowError("Coffee item not found.");
                                btnUpdateCoffee.Enabled = false;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading coffee details: " + ex.Message);
                btnUpdateCoffee.Enabled = false;
            }
        }

        protected void btnUpdateCoffee_Click(object sender, EventArgs e)
        {
            string newlySavedPhysicalPath = null;

            try
            {
                int id;
                if (!int.TryParse(hfCoffeeID.Value, out id) || id <= 0)
                {
                    ShowError("Invalid coffee ID.");
                    return;
                }

                string name = txtName.Text.Trim();
                string description = txtDescription.Text.Trim();
                decimal price;
                int offerPercent = 0;
                int qty;

                if (string.IsNullOrWhiteSpace(name))
                {
                    ShowError("Please enter coffee name.");
                    return;
                }

                if (!decimal.TryParse(txtPrice.Text.Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out price) || price <= 0m)
                {
                    ShowError("Please enter a valid price greater than 0.");
                    return;
                }

                string offerText = txtOffer.Text.Trim();
                if (!string.IsNullOrEmpty(offerText))
                {
                    if (!int.TryParse(offerText, NumberStyles.Integer, CultureInfo.InvariantCulture, out offerPercent) ||
                        offerPercent < 0 || offerPercent > 99)
                    {
                        ShowError("Offer percentage must be a whole number between 0 and 99.");
                        return;
                    }
                }

                if (!int.TryParse(txtQty.Text.Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out qty) || qty < 0)
                {
                    ShowError("Please enter a valid quantity.");
                    return;
                }

                price = Math.Round(price, 2);
                decimal? newPrice = null;

                if (offerPercent > 0)
                {
                    decimal discountAmount = Math.Round((price * offerPercent) / 100m, 2);
                    newPrice = Math.Max(0.01m, price - discountAmount);
                }

                string oldImagePath = string.IsNullOrWhiteSpace(hfOldImage.Value) ? null : hfOldImage.Value.Trim();
                string finalImagePath = oldImagePath;
                bool uploadedNewImage = false;

                if (fuImage.HasFile)
                {
                    if (fuImage.PostedFile.ContentLength > MaxImageSizeBytes)
                    {
                        ShowError("Image size must not exceed 20 MB.");
                        return;
                    }

                    string ext = Path.GetExtension(fuImage.FileName).ToLowerInvariant();
                    if (ext == ".jpg" || ext == ".jpeg" || ext == ".png" || ext == ".webp")
                    {
                        string folderPath = Server.MapPath("~/images/");
                        if (!Directory.Exists(folderPath))
                        {
                            Directory.CreateDirectory(folderPath);
                        }

                        string fileName = Guid.NewGuid().ToString("N") + ext;
                        newlySavedPhysicalPath = Path.Combine(folderPath, fileName);
                        fuImage.SaveAs(newlySavedPhysicalPath);

                        finalImagePath = "~/images/" + fileName;
                        uploadedNewImage = true;
                    }
                    else
                    {
                        ShowError("Only JPG, JPEG, PNG, and WEBP formats are allowed.");
                        return;
                    }
                }

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string ensureColSql = @"
                        IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                        END;";

                    using (SqlCommand schemaCmd = new SqlCommand(ensureColSql, con))
                    {
                        schemaCmd.ExecuteNonQuery();
                    }

                    const string query = @"
                        UPDATE dbo.Coffee 
                        SET Name = @Name, 
                            Description = @Description, 
                            Price = @Price, 
                            New_Price = @New_Price,
                            Quantity = @Quantity, 
                            ImageUrl = @ImageUrl 
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                        cmd.Parameters.Add("@Name", SqlDbType.NVarChar, 150).Value = name;
                        cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 500).Value =
                            string.IsNullOrEmpty(description) ? (object)DBNull.Value : description;

                        SqlParameter priceParam = cmd.Parameters.Add("@Price", SqlDbType.Decimal);
                        priceParam.Precision = 18;
                        priceParam.Scale = 2;
                        priceParam.Value = price;

                        SqlParameter newPriceParam = cmd.Parameters.Add("@New_Price", SqlDbType.Decimal);
                        newPriceParam.Precision = 18;
                        newPriceParam.Scale = 2;
                        newPriceParam.Value = newPrice.HasValue ? (object)newPrice.Value : DBNull.Value;

                        cmd.Parameters.Add("@Quantity", SqlDbType.Int).Value = qty;
                        cmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 1000).Value =
                            string.IsNullOrEmpty(finalImagePath) ? (object)DBNull.Value : finalImagePath;

                        int rowsAffected = cmd.ExecuteNonQuery();
                        if (rowsAffected == 0)
                        {
                            DeletePhysicalFile(newlySavedPhysicalPath);
                            ShowError("Coffee item not found or could not be updated.");
                            return;
                        }
                    }
                }

                if (uploadedNewImage && !string.IsNullOrEmpty(oldImagePath))
                {
                    string oldVirtual = oldImagePath.StartsWith("~/") ? oldImagePath : "~/images/" + oldImagePath.TrimStart('/');
                    if (oldVirtual.StartsWith("~/images/", StringComparison.OrdinalIgnoreCase))
                    {
                        DeletePhysicalFile(Server.MapPath(oldVirtual));
                    }
                }

                string redirectUrl = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Coffee.aspx"));
                ClientScript.RegisterStartupScript(
                    GetType(),
                    "coffeeUpdated",
                    "alert('Coffee updated successfully!'); window.location='" + redirectUrl + "';",
                    true);
            }
            catch (Exception ex)
            {
                DeletePhysicalFile(newlySavedPhysicalPath);
                ShowError("Error updating coffee: " + ex.Message);
            }
        }

        private void DeletePhysicalFile(string physicalPath)
        {
            if (string.IsNullOrEmpty(physicalPath))
                return;

            try
            {
                if (File.Exists(physicalPath))
                {
                    File.Delete(physicalPath);
                }
            }
            catch
            {
            }
        }

        private void ShowError(string message)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.Visible = true;
        }
    }
}