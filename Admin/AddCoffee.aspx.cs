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
    public partial class AddCoffee : System.Web.UI.Page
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
                lblMsg.Visible = false;
            }
        }

        protected void btnAddCoffee_Click(object sender, EventArgs e)
        {
            string savedPhysicalPath = null;

            try
            {
                string name = txtName.Text.Trim();
                string description = txtDescription.Text.Trim();
                string priceText = txtPrice.Text.Trim();
                string offerText = txtOffer.Text.Trim();
                string qtyText = txtQty.Text.Trim();

                if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(priceText) || string.IsNullOrEmpty(qtyText))
                {
                    ShowError("Please fill in all required fields.");
                    return;
                }

                decimal price;
                int offerPercent = 0;
                int qty;

                if (!decimal.TryParse(priceText, NumberStyles.Any, CultureInfo.InvariantCulture, out price) || price <= 0m)
                {
                    ShowError("Please enter a valid price greater than 0.");
                    return;
                }

                if (!string.IsNullOrEmpty(offerText))
                {
                    if (!int.TryParse(offerText, NumberStyles.Integer, CultureInfo.InvariantCulture, out offerPercent) ||
                        offerPercent < 0 || offerPercent > 99)
                    {
                        ShowError("Offer percentage must be a whole number between 0 and 99.");
                        return;
                    }
                }

                if (!int.TryParse(qtyText, NumberStyles.Integer, CultureInfo.InvariantCulture, out qty) || qty < 0)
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

                string imagePath = null;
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
                        savedPhysicalPath = Path.Combine(folderPath, fileName);
                        fuImage.SaveAs(savedPhysicalPath);
                        imagePath = "~/images/" + fileName;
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

                    // Ensure New_Price column exists in dbo.Coffee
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
                        INSERT INTO dbo.Coffee (Name, Description, Price, New_Price, Quantity, ImageUrl) 
                        VALUES (@Name, @Description, @Price, @New_Price, @Quantity, @ImageUrl)";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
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
                            string.IsNullOrEmpty(imagePath) ? (object)DBNull.Value : imagePath;

                        cmd.ExecuteNonQuery();
                    }
                }

                string redirectUrl = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Coffee.aspx"));
                ClientScript.RegisterStartupScript(
                    GetType(),
                    "coffeeAdded",
                    "alert('Coffee added successfully!'); window.location='" + redirectUrl + "';",
                    true);
            }
            catch (Exception ex)
            {
                if (!string.IsNullOrEmpty(savedPhysicalPath) && File.Exists(savedPhysicalPath))
                {
                    try { File.Delete(savedPhysicalPath); } catch { }
                }

                ShowError("An error occurred: " + ex.Message);
            }
        }

        private void ShowError(string message)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.CssClass = "form-message text-danger";
            lblMsg.Visible = true;
        }
    }
}