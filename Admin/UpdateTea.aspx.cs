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
    public partial class UpdateTea : System.Web.UI.Page
    {
        private const int MaxImageSizeBytes = 20 * 1024 * 1024; // 20 MB

        protected void Page_Load(object sender, EventArgs e)
        {
            UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;

            if (!IsPostBack)
            {
                int teaId;
                if (!int.TryParse(Request.QueryString["id"], out teaId) || teaId <= 0)
                {
                    ShowError("Invalid tea ID.");
                    btnUpdateTea.Enabled = false;
                    return;
                }

                LoadTeaDetails(teaId);
            }
        }

        private void LoadTeaDetails(int teaId)
        {
            ConnectionStringSettings connSettings = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (connSettings == null || string.IsNullOrWhiteSpace(connSettings.ConnectionString))
            {
                ShowError("Database connection string 'TeaMartDB' is missing in Web.config.");
                btnUpdateTea.Enabled = false;
                return;
            }

            try
            {
                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    const string query = @"
                        SELECT Id, Image, Name, Description, Price, New_Price, qty
                        FROM dbo.Tea
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = teaId;

                        con.Open();
                        using (SqlDataReader reader = cmd.ExecuteReader())
                        {
                            if (!reader.Read())
                            {
                                ShowError("Tea product not found.");
                                btnUpdateTea.Enabled = false;
                                return;
                            }

                            hfTeaID.Value = reader["Id"].ToString();
                            txtName.Text = reader["Name"] == DBNull.Value ? string.Empty : reader["Name"].ToString().Trim();
                            txtDescription.Text = reader["Description"] == DBNull.Value ? string.Empty : reader["Description"].ToString().Trim();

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

                            txtQty.Text = reader["qty"] == DBNull.Value ? "0" : reader["qty"].ToString().Trim();

                            string imagePath = reader["Image"] == DBNull.Value ? string.Empty : reader["Image"].ToString().Trim();
                            hfOldImage.Value = imagePath;

                            if (!string.IsNullOrWhiteSpace(imagePath))
                            {
                                imgCurrent.ImageUrl = GetDisplayImageUrl(imagePath);
                                imgCurrent.Visible = true;
                            }
                            else
                            {
                                imgCurrent.Visible = false;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Could not load tea details: " + ex.Message);
                btnUpdateTea.Enabled = false;
            }
        }

        protected void btnUpdateTea_Click(object sender, EventArgs e)
        {
            Page.Validate("UpdateTea");

            if (!Page.IsValid)
                return;

            int teaId;
            if (!int.TryParse(hfTeaID.Value, out teaId) || teaId <= 0)
            {
                ShowError("Invalid tea ID.");
                return;
            }

            string teaName = txtName.Text.Trim();
            string description = txtDescription.Text.Trim();

            if (string.IsNullOrWhiteSpace(teaName) || teaName.Length > 100)
            {
                ShowError("Tea name is required and must be 100 characters or fewer.");
                return;
            }

            if (string.IsNullOrWhiteSpace(description) || description.Length > 1000)
            {
                ShowError("Description is required and must be 1000 characters or fewer.");
                return;
            }

            decimal price;
            int offerPercent = 0;
            int quantity;

            if (!decimal.TryParse(txtPrice.Text.Trim(), NumberStyles.Number, CultureInfo.InvariantCulture, out price) ||
                price <= 0m || price > 1000000m)
            {
                ShowError("Enter a valid price between 0.01 and 1,000,000.");
                return;
            }

            string rawOffer = txtOffer.Text.Trim();
            if (!string.IsNullOrEmpty(rawOffer))
            {
                if (!int.TryParse(rawOffer, NumberStyles.Integer, CultureInfo.InvariantCulture, out offerPercent) ||
                    offerPercent < 0 || offerPercent > 99)
                {
                    ShowError("Offer percentage must be a whole number between 0 and 99.");
                    return;
                }
            }

            if (!int.TryParse(txtQty.Text.Trim(), NumberStyles.Integer, CultureInfo.InvariantCulture, out quantity) ||
                quantity < 0 || quantity > 1000000)
            {
                ShowError("Enter a valid whole-number quantity between 0 and 1,000,000.");
                return;
            }

            price = Math.Round(price, 2);
            decimal? newPrice = null;

            if (offerPercent > 0)
            {
                decimal discountAmount = Math.Round((price * offerPercent) / 100m, 2);
                newPrice = Math.Max(0.01m, price - discountAmount);
            }

            ConnectionStringSettings connSettings = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (connSettings == null || string.IsNullOrWhiteSpace(connSettings.ConnectionString))
            {
                ShowError("Database connection string 'TeaMartDB' is missing in Web.config.");
                return;
            }

            string oldImagePath = string.IsNullOrWhiteSpace(hfOldImage.Value) ? null : hfOldImage.Value.Trim();
            string finalImagePath = oldImagePath;
            string newlySavedPhysicalPath = null;
            bool uploadedNewImage = false;

            try
            {
                if (fuImage.HasFile)
                {
                    if (fuImage.PostedFile.ContentLength > MaxImageSizeBytes)
                    {
                        ShowError("Image size must not exceed 20 MB.");
                        return;
                    }

                    string extension = Path.GetExtension(fuImage.FileName);
                    extension = string.IsNullOrEmpty(extension) ? string.Empty : extension.ToLowerInvariant();

                    if (extension != ".jpg" &&
                        extension != ".jpeg" &&
                        extension != ".png" &&
                        extension != ".webp")
                    {
                        ShowError("Invalid image format. Allowed formats: .jpg, .jpeg, .png, .webp.");
                        return;
                    }

                    string folder = Server.MapPath("~/Images/");
                    if (!Directory.Exists(folder))
                    {
                        Directory.CreateDirectory(folder);
                    }

                    string fileName = Guid.NewGuid().ToString("N") + extension;
                    newlySavedPhysicalPath = Path.Combine(folder, fileName);
                    fuImage.SaveAs(newlySavedPhysicalPath);

                    finalImagePath = "~/Images/" + fileName;
                    uploadedNewImage = true;
                }

                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    const string query = @"
                        UPDATE dbo.Tea
                        SET Image = @Image,
                            Name = @Name,
                            Description = @Description,
                            Price = @Price,
                            New_Price = @New_Price,
                            qty = @qty
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Image", SqlDbType.NVarChar, 500)
                            .Value = (object)finalImagePath ?? DBNull.Value;

                        cmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100)
                            .Value = teaName;

                        cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 1000)
                            .Value = description;

                        SqlParameter priceParam = cmd.Parameters.Add("@Price", SqlDbType.Decimal);
                        priceParam.Precision = 18;
                        priceParam.Scale = 2;
                        priceParam.Value = price;

                        SqlParameter newPriceParam = cmd.Parameters.Add("@New_Price", SqlDbType.Decimal);
                        newPriceParam.Precision = 18;
                        newPriceParam.Scale = 2;
                        newPriceParam.Value = newPrice.HasValue ? (object)newPrice.Value : DBNull.Value;

                        cmd.Parameters.Add("@qty", SqlDbType.Int)
                            .Value = quantity;

                        cmd.Parameters.Add("@Id", SqlDbType.Int)
                            .Value = teaId;

                        con.Open();
                        int rowsAffected = cmd.ExecuteNonQuery();

                        if (rowsAffected == 0)
                        {
                            DeletePhysicalFile(newlySavedPhysicalPath);
                            ShowError("Tea product not found or could not be updated.");
                            return;
                        }
                    }
                }

                if (uploadedNewImage && !string.IsNullOrWhiteSpace(oldImagePath))
                {
                    DeleteOldImageIfLocal(oldImagePath);
                }

                string redirectUrl = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Tea.aspx"));
                ClientScript.RegisterStartupScript(
                    GetType(),
                    "updateSuccess",
                    "alert('Tea updated successfully!'); window.location='" + redirectUrl + "';",
                    true);
            }
            catch (Exception ex)
            {
                DeletePhysicalFile(newlySavedPhysicalPath);
                ShowError("Could not update tea: " + ex.Message);
            }
        }

        private string GetDisplayImageUrl(string path)
        {
            if (path.StartsWith("~/", StringComparison.Ordinal) ||
                path.StartsWith("/", StringComparison.Ordinal) ||
                path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                return path;
            }

            return "~/Images/" + path;
        }

        private void DeleteOldImageIfLocal(string imagePath)
        {
            try
            {
                if (imagePath.StartsWith("~/Images/", StringComparison.OrdinalIgnoreCase))
                {
                    DeletePhysicalFile(Server.MapPath(imagePath));
                }
            }
            catch
            {
                // Ignore old image cleanup failure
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
                // Ignore file cleanup failure
            }
        }

        private void ShowError(string message)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.Visible = true;
        }
    }
}