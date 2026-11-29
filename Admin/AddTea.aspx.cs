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
    public partial class AddTea : System.Web.UI.Page
    {
        private const int MaxImageSizeBytes = 20 * 1024 * 1024; // 20 MB

        protected void Page_Load(object sender, EventArgs e)
        {
            UnobtrusiveValidationMode = UnobtrusiveValidationMode.None;
        }

        protected void btnInsert_Click(object sender, EventArgs e)
        {
            Page.Validate("AddTea");

            if (!Page.IsValid)
                return;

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

            string imagePath = null;
            string savedPhysicalPath = null;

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
                    savedPhysicalPath = Path.Combine(folder, fileName);
                    fuImage.SaveAs(savedPhysicalPath);

                    imagePath = "~/Images/" + fileName;
                }

                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    const string query = @"
                        INSERT INTO dbo.Tea
                            (Image, Name, Description, Price, qty, Ratings, New_Price)
                        VALUES
                            (@Image, @Name, @Description, @Price, @qty, @Ratings, @New_Price)";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Image", SqlDbType.NVarChar, 500)
                            .Value = (object)imagePath ?? DBNull.Value;

                        cmd.Parameters.Add("@Name", SqlDbType.NVarChar, 100)
                            .Value = teaName;

                        cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 1000)
                            .Value = description;

                        SqlParameter priceParam = cmd.Parameters.Add("@Price", SqlDbType.Decimal);
                        priceParam.Precision = 18;
                        priceParam.Scale = 2;
                        priceParam.Value = price;

                        cmd.Parameters.Add("@qty", SqlDbType.Int)
                            .Value = quantity;

                        cmd.Parameters.Add("@Ratings", SqlDbType.Int)
                            .Value = 0;

                        SqlParameter newPriceParam = cmd.Parameters.Add("@New_Price", SqlDbType.Decimal);
                        newPriceParam.Precision = 18;
                        newPriceParam.Scale = 2;
                        newPriceParam.Value = newPrice.HasValue ? (object)newPrice.Value : DBNull.Value;

                        con.Open();
                        cmd.ExecuteNonQuery();
                    }
                }

                string redirectUrl = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Tea.aspx"));
                ClientScript.RegisterStartupScript(
                    GetType(),
                    "success",
                    "alert('Tea added successfully!'); window.location='" + redirectUrl + "';",
                    true);
            }
            catch (Exception ex)
            {
                if (!string.IsNullOrEmpty(savedPhysicalPath) && File.Exists(savedPhysicalPath))
                {
                    try
                    {
                        File.Delete(savedPhysicalPath);
                    }
                    catch
                    {
                    }
                }

                ShowError("Could not save tea: " + ex.Message);
            }
        }

        private void ShowError(string message)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.Visible = true;
        }
    }
}