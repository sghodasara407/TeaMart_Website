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
    public partial class Add_offers : System.Web.UI.Page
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
                lblMessage.Visible = false;
            }
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            string savedPhysicalPath = null;

            try
            {
                string category = ddlCategory.SelectedValue;
                string title = txtTitle.Text.Trim();
                string description = txtDescription.Text.Trim();
                string rawDiscount = txtDiscount.Text.Trim().Replace("%", "").Trim();
                string validFromText = txtValidFrom.Text.Trim();
                string validToText = txtValidTo.Text.Trim();
                string buttonText = string.IsNullOrWhiteSpace(txtButtonText.Text) ? "SHOP NOW" : txtButtonText.Text.Trim();
                string defaultRedirect = category == "Coffee" ? "~/User/Coffee.aspx" : (category == "All" ? "~/User/Home.aspx" : "~/User/Tea.aspx");
                string redirectUrl = string.IsNullOrWhiteSpace(txtRedirectUrl.Text) ? defaultRedirect : txtRedirectUrl.Text.Trim();

                if (string.IsNullOrEmpty(title) || string.IsNullOrEmpty(rawDiscount))
                {
                    ShowError("Please enter required fields (Title & Discount).");
                    return;
                }

                decimal discountPercent;
                if (!decimal.TryParse(rawDiscount, NumberStyles.Any, CultureInfo.InvariantCulture, out discountPercent) ||
                    discountPercent < 0m || discountPercent > 99m)
                {
                    ShowError("Please enter a valid discount percentage between 0 and 99.");
                    return;
                }

                DateTime validFromDate = DateTime.MinValue;
                bool hasValidFrom = !string.IsNullOrEmpty(validFromText) &&
                    DateTime.TryParseExact(validFromText, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out validFromDate);

                DateTime validToDate = DateTime.MinValue;
                bool hasValidTo = !string.IsNullOrEmpty(validToText) &&
                    DateTime.TryParseExact(validToText, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out validToDate);

                if (hasValidFrom && hasValidTo && validToDate < validFromDate)
                {
                    ShowError("'Valid To' date cannot be earlier than 'Valid From' date.");
                    return;
                }

                string imageUrl = category == "Coffee" ? "~/images/C1.jpg" : "~/images/T1.jpg";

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
                        imageUrl = "~/images/" + fileName;
                    }
                    else
                    {
                        ShowError("Only JPG, JPEG, PNG and WEBP formats are allowed.");
                        return;
                    }
                }

                string discountDisplay = discountPercent.ToString("0.##", CultureInfo.InvariantCulture) + "%";
                int updatedCount = 0;

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    // Ensure Category column on Offers & New_Price column on Coffee exist
                    const string schemaCheckSql = @"
                        IF COL_LENGTH('dbo.Offers', 'Category') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Offers ADD Category NVARCHAR(50) NULL;
                        END;

                        IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                        END;";

                    using (SqlCommand schemaCmd = new SqlCommand(schemaCheckSql, con))
                    {
                        schemaCmd.ExecuteNonQuery();
                    }

                    using (SqlTransaction tran = con.BeginTransaction())
                    {
                        try
                        {
                            // 1. Insert Offer into dbo.Offers
                            const string insertOfferQuery = @"
                                INSERT INTO dbo.Offers 
                                    (Category, Title, Description, Discount, ImageUrl, ValidFrom, ValidTo, ButtonText, RedirectUrl, Created_at) 
                                VALUES 
                                    (@Category, @Title, @Description, @Discount, @ImageUrl, @ValidFrom, @ValidTo, @ButtonText, @RedirectUrl, GETDATE())";

                            using (SqlCommand cmd = new SqlCommand(insertOfferQuery, con, tran))
                            {
                                cmd.Parameters.Add("@Category", SqlDbType.NVarChar, 50).Value = category;
                                cmd.Parameters.Add("@Title", SqlDbType.NVarChar, 150).Value = title;
                                cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 500).Value =
                                    string.IsNullOrEmpty(description) ? (object)DBNull.Value : description;
                                cmd.Parameters.Add("@Discount", SqlDbType.NVarChar, 50).Value = discountDisplay;
                                cmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 500).Value = imageUrl;
                                cmd.Parameters.Add("@ValidFrom", SqlDbType.DateTime).Value =
                                    hasValidFrom ? (object)validFromDate : DBNull.Value;
                                cmd.Parameters.Add("@ValidTo", SqlDbType.DateTime).Value =
                                    hasValidTo ? (object)validToDate : DBNull.Value;
                                cmd.Parameters.Add("@ButtonText", SqlDbType.NVarChar, 100).Value = buttonText;
                                cmd.Parameters.Add("@RedirectUrl", SqlDbType.NVarChar, 300).Value = redirectUrl;

                                cmd.ExecuteNonQuery();
                            }

                            // 2. Bulk Update New_Price for Selected Category (Tea / Coffee / All)
                            if (category == "Tea" || category == "All")
                            {
                                updatedCount += ApplyDiscountToTable(con, tran, "dbo.Tea", discountPercent);
                            }

                            if (category == "Coffee" || category == "All")
                            {
                                updatedCount += ApplyDiscountToTable(con, tran, "dbo.Coffee", discountPercent);
                            }

                            tran.Commit();
                        }
                        catch
                        {
                            tran.Rollback();
                            throw;
                        }
                    }
                }

                string targetLabel = category == "All" ? "Tea & Coffee" : category;
                string successMsg = discountPercent > 0m
                    ? string.Format(CultureInfo.InvariantCulture, "Offer added! {0}% discount applied to {1} ({2} products updated).", discountPercent.ToString("0.##", CultureInfo.InvariantCulture), targetLabel, updatedCount)
                    : string.Format(CultureInfo.InvariantCulture, "Offer added and previous offer prices cleared for {0}.", targetLabel);

                string safeAlert = HttpUtility.JavaScriptStringEncode(successMsg);
                string redirectTarget = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Offers.aspx"));

                ClientScript.RegisterStartupScript(
                    GetType(),
                    "offerSuccess",
                    "alert('" + safeAlert + "'); window.location='" + redirectTarget + "';",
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

        private int ApplyDiscountToTable(SqlConnection con, SqlTransaction tran, string tableName, decimal discountPercent)
        {
            string sql;
            if (discountPercent > 0m)
            {
                sql = @"
                    UPDATE " + tableName + @"
                    SET New_Price = CASE
                        WHEN ROUND(CAST(Price AS DECIMAL(18, 2)) - (CAST(Price AS DECIMAL(18, 2)) * @Pct / 100.0), 2) < 0.01 THEN 0.01
                        ELSE ROUND(CAST(Price AS DECIMAL(18, 2)) - (CAST(Price AS DECIMAL(18, 2)) * @Pct / 100.0), 2)
                    END
                    WHERE Price > 0";
            }
            else
            {
                sql = "UPDATE " + tableName + " SET New_Price = NULL";
            }

            using (SqlCommand cmd = new SqlCommand(sql, con, tran))
            {
                if (discountPercent > 0m)
                {
                    SqlParameter pctParam = cmd.Parameters.Add("@Pct", SqlDbType.Decimal);
                    pctParam.Precision = 5;
                    pctParam.Scale = 2;
                    pctParam.Value = discountPercent;
                }

                return cmd.ExecuteNonQuery();
            }
        }

        private void ShowError(string message)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.CssClass = "form-message text-danger";
            lblMessage.Visible = true;
        }
    }
}