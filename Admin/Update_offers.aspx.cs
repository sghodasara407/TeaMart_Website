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
    public partial class Update_offers : System.Web.UI.Page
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
                int offerId;
                if (int.TryParse(Request.QueryString["id"], out offerId) && offerId > 0)
                {
                    hfOfferId.Value = offerId.ToString(CultureInfo.InvariantCulture);
                    LoadOfferDetails(offerId);
                }
                else
                {
                    Response.Redirect("~/Admin/Offers.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
        }

        private void LoadOfferDetails(int id)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string ensureColSql = @"
                        IF COL_LENGTH('dbo.Offers', 'Category') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Offers ADD Category NVARCHAR(50) NULL;
                        END;";

                    using (SqlCommand schemaCmd = new SqlCommand(ensureColSql, con))
                    {
                        schemaCmd.ExecuteNonQuery();
                    }

                    const string query = "SELECT * FROM dbo.Offers WHERE Id = @Id";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;

                        using (SqlDataReader dr = cmd.ExecuteReader())
                        {
                            if (dr.Read())
                            {
                                txtTitle.Text = dr["Title"] != DBNull.Value ? dr["Title"].ToString().Trim() : string.Empty;
                                txtDescription.Text = dr["Description"] != DBNull.Value ? dr["Description"].ToString().Trim() : string.Empty;

                                string rawDiscount = dr["Discount"] != DBNull.Value ? dr["Discount"].ToString().Replace("%", "").Trim() : string.Empty;
                                txtDiscount.Text = rawDiscount;

                                if (dr["ValidFrom"] != DBNull.Value)
                                {
                                    txtValidFrom.Text = Convert.ToDateTime(dr["ValidFrom"]).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                                }

                                if (dr["ValidTo"] != DBNull.Value)
                                {
                                    txtValidTo.Text = Convert.ToDateTime(dr["ValidTo"]).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                                }

                                txtButtonText.Text = dr["ButtonText"] != DBNull.Value ? dr["ButtonText"].ToString().Trim() : "SHOP NOW";
                                string redirectUrl = dr["RedirectUrl"] != DBNull.Value ? dr["RedirectUrl"].ToString().Trim() : "~/User/Tea.aspx";
                                txtRedirectUrl.Text = redirectUrl;

                                string savedCategory = string.Empty;
                                for (int i = 0; i < dr.FieldCount; i++)
                                {
                                    if (dr.GetName(i).Equals("Category", StringComparison.OrdinalIgnoreCase) && dr[i] != DBNull.Value)
                                    {
                                        savedCategory = dr[i].ToString().Trim();
                                        break;
                                    }
                                }

                                if (string.IsNullOrEmpty(savedCategory))
                                {
                                    if (redirectUrl.IndexOf("Coffee", StringComparison.OrdinalIgnoreCase) >= 0)
                                        savedCategory = "Coffee";
                                    else if (redirectUrl.IndexOf("Home", StringComparison.OrdinalIgnoreCase) >= 0)
                                        savedCategory = "All";
                                    else
                                        savedCategory = "Tea";
                                }

                                if (ddlCategory.Items.FindByValue(savedCategory) != null)
                                {
                                    ddlCategory.SelectedValue = savedCategory;
                                }
                                hfOldCategory.Value = savedCategory;

                                string imgPath = dr["ImageUrl"] != DBNull.Value && !string.IsNullOrWhiteSpace(dr["ImageUrl"].ToString())
                                    ? dr["ImageUrl"].ToString().Trim()
                                    : "~/images/T1.jpg";

                                hfCurrentImage.Value = imgPath;
                                imgPreview.ImageUrl = imgPath.StartsWith("~") || imgPath.StartsWith("/") ? imgPath : "~/images/" + imgPath;
                            }
                            else
                            {
                                Response.Redirect("~/Admin/Offers.aspx", false);
                                Context.ApplicationInstance.CompleteRequest();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowError("Error loading offer: " + ex.Message);
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            string newlySavedPhysicalPath = null;

            try
            {
                int id;
                if (!int.TryParse(hfOfferId.Value, out id) || id <= 0)
                {
                    ShowError("Invalid offer ID.");
                    return;
                }

                string oldCategory = hfOldCategory.Value;
                string newCategory = ddlCategory.SelectedValue;
                string title = txtTitle.Text.Trim();
                string description = txtDescription.Text.Trim();
                string rawDiscount = txtDiscount.Text.Trim().Replace("%", "").Trim();
                string validFromText = txtValidFrom.Text.Trim();
                string validToText = txtValidTo.Text.Trim();
                string buttonText = string.IsNullOrWhiteSpace(txtButtonText.Text) ? "SHOP NOW" : txtButtonText.Text.Trim();
                string defaultRedirect = newCategory == "Coffee" ? "~/User/Coffee.aspx" : (newCategory == "All" ? "~/User/Home.aspx" : "~/User/Tea.aspx");
                string redirectUrl = string.IsNullOrWhiteSpace(txtRedirectUrl.Text) ? defaultRedirect : txtRedirectUrl.Text.Trim();

                if (string.IsNullOrEmpty(title) || string.IsNullOrEmpty(rawDiscount))
                {
                    ShowError("Please fill in all required fields (Title & Discount).");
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

                string oldImageUrl = hfCurrentImage.Value;
                string finalImageUrl = oldImageUrl;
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

                        finalImageUrl = "~/images/" + fileName;
                        uploadedNewImage = true;
                    }
                    else
                    {
                        ShowError("Only JPG, JPEG, PNG, and WEBP formats are allowed.");
                        return;
                    }
                }

                string discountDisplay = discountPercent.ToString("0.##", CultureInfo.InvariantCulture) + "%";
                int updatedProductCount = 0;

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    // Ensure required columns exist & check if Updated_at is a writable datetime column (not timestamp)
                    const string schemaCheckSql = @"
                        IF COL_LENGTH('dbo.Offers', 'Category') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Offers ADD Category NVARCHAR(50) NULL;
                        END;

                        IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                        END;

                        SELECT COUNT(1)
                        FROM INFORMATION_SCHEMA.COLUMNS
                        WHERE TABLE_SCHEMA = 'dbo'
                          AND TABLE_NAME = 'Offers'
                          AND COLUMN_NAME = 'Updated_at'
                          AND DATA_TYPE <> 'timestamp';";

                    bool hasWritableUpdatedAt = false;
                    using (SqlCommand schemaCmd = new SqlCommand(schemaCheckSql, con))
                    {
                        object res = schemaCmd.ExecuteScalar();
                        hasWritableUpdatedAt = (res != null && Convert.ToInt32(res) > 0);
                    }

                    using (SqlTransaction tran = con.BeginTransaction())
                    {
                        try
                        {
                            string updateOfferQuery = hasWritableUpdatedAt
                                ? @"UPDATE dbo.Offers 
                                    SET Category = @Category,
                                        Title = @Title,
                                        Description = @Description,
                                        Discount = @Discount,
                                        ImageUrl = @ImageUrl,
                                        ValidFrom = @ValidFrom,
                                        ValidTo = @ValidTo,
                                        ButtonText = @ButtonText,
                                        RedirectUrl = @RedirectUrl,
                                        Updated_at = GETDATE()
                                    WHERE Id = @Id"
                                : @"UPDATE dbo.Offers 
                                    SET Category = @Category,
                                        Title = @Title,
                                        Description = @Description,
                                        Discount = @Discount,
                                        ImageUrl = @ImageUrl,
                                        ValidFrom = @ValidFrom,
                                        ValidTo = @ValidTo,
                                        ButtonText = @ButtonText,
                                        RedirectUrl = @RedirectUrl
                                    WHERE Id = @Id";

                            using (SqlCommand cmd = new SqlCommand(updateOfferQuery, con, tran))
                            {
                                cmd.Parameters.Add("@Category", SqlDbType.NVarChar, 50).Value = newCategory;
                                cmd.Parameters.Add("@Title", SqlDbType.NVarChar, 150).Value = title;
                                cmd.Parameters.Add("@Description", SqlDbType.NVarChar, 500).Value =
                                    string.IsNullOrEmpty(description) ? (object)DBNull.Value : description;
                                cmd.Parameters.Add("@Discount", SqlDbType.NVarChar, 50).Value = discountDisplay;
                                cmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 500).Value = finalImageUrl;
                                cmd.Parameters.Add("@ValidFrom", SqlDbType.DateTime).Value =
                                    hasValidFrom ? (object)validFromDate : DBNull.Value;
                                cmd.Parameters.Add("@ValidTo", SqlDbType.DateTime).Value =
                                    hasValidTo ? (object)validToDate : DBNull.Value;
                                cmd.Parameters.Add("@ButtonText", SqlDbType.NVarChar, 100).Value = buttonText;
                                cmd.Parameters.Add("@RedirectUrl", SqlDbType.NVarChar, 300).Value = redirectUrl;
                                cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;

                                cmd.ExecuteNonQuery();
                            }

                            // If category changed (e.g. Tea -> Coffee), recalculate or reset the old category first
                            if (!string.IsNullOrEmpty(oldCategory) && !oldCategory.Equals(newCategory, StringComparison.OrdinalIgnoreCase))
                            {
                                if ((oldCategory == "Tea" || oldCategory == "All") && newCategory == "Coffee")
                                {
                                    RecalculateCategoryFromRemainingOffers(con, tran, "dbo.Tea", "Tea");
                                }
                                else if ((oldCategory == "Coffee" || oldCategory == "All") && newCategory == "Tea")
                                {
                                    RecalculateCategoryFromRemainingOffers(con, tran, "dbo.Coffee", "Coffee");
                                }
                            }

                            // Apply updated discount to selected category products immediately
                            if (newCategory == "Tea" || newCategory == "All")
                            {
                                updatedProductCount += ApplyDiscountToTable(con, tran, "dbo.Tea", discountPercent);
                            }

                            if (newCategory == "Coffee" || newCategory == "All")
                            {
                                updatedProductCount += ApplyDiscountToTable(con, tran, "dbo.Coffee", discountPercent);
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

                // Delete old uploaded image if replaced (keep default T1.jpg / C1.jpg untouched)
                if (uploadedNewImage && !string.IsNullOrWhiteSpace(oldImageUrl) &&
                    !oldImageUrl.EndsWith("/T1.jpg", StringComparison.OrdinalIgnoreCase) &&
                    !oldImageUrl.EndsWith("/C1.jpg", StringComparison.OrdinalIgnoreCase))
                {
                    string oldVirtual = oldImageUrl.StartsWith("~/") ? oldImageUrl : "~/images/" + oldImageUrl.TrimStart('/');
                    if (oldVirtual.StartsWith("~/images/", StringComparison.OrdinalIgnoreCase))
                    {
                        DeletePhysicalFile(Server.MapPath(oldVirtual));
                    }
                }

                string targetLabel = newCategory == "All" ? "Tea & Coffee" : newCategory;
                string successMsg = discountPercent > 0m
                    ? string.Format(CultureInfo.InvariantCulture, "Offer updated! {0}% discount applied to {1} ({2} products updated).", discountPercent.ToString("0.##", CultureInfo.InvariantCulture), targetLabel, updatedProductCount)
                    : string.Format(CultureInfo.InvariantCulture, "Offer updated and offer prices cleared for {0}.", targetLabel);

                string safeAlert = HttpUtility.JavaScriptStringEncode(successMsg);
                string redirectTarget = HttpUtility.JavaScriptStringEncode(ResolveUrl("~/Admin/Offers.aspx"));

                ClientScript.RegisterStartupScript(
                    GetType(),
                    "offerUpdated",
                    "alert('" + safeAlert + "'); window.location='" + redirectTarget + "';",
                    true);
            }
            catch (Exception ex)
            {
                DeletePhysicalFile(newlySavedPhysicalPath);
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

        private void RecalculateCategoryFromRemainingOffers(SqlConnection con, SqlTransaction tran, string tableName, string categoryName)
        {
            decimal activeDiscount = 0m;

            const string findOfferSql = @"
                SELECT TOP 1 Discount
                FROM dbo.Offers
                WHERE (
                        Category = @Cat
                        OR Category = 'All'
                        OR (Category IS NULL AND (RedirectUrl LIKE '%' + @Cat + '%' OR RedirectUrl LIKE '%Home%'))
                      )
                  AND (ValidTo IS NULL OR CAST(ValidTo AS DATE) >= CAST(GETDATE() AS DATE))
                ORDER BY Id DESC";

            using (SqlCommand findCmd = new SqlCommand(findOfferSql, con, tran))
            {
                findCmd.Parameters.Add("@Cat", SqlDbType.NVarChar, 50).Value = categoryName;
                object res = findCmd.ExecuteScalar();
                if (res != null && res != DBNull.Value)
                {
                    string rawPct = res.ToString().Replace("%", "").Trim();
                    decimal parsedPct;
                    if (decimal.TryParse(rawPct, NumberStyles.Any, CultureInfo.InvariantCulture, out parsedPct) &&
                        parsedPct > 0m && parsedPct <= 99m)
                    {
                        activeDiscount = parsedPct;
                    }
                }
            }

            ApplyDiscountToTable(con, tran, tableName, activeDiscount);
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
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.CssClass = "form-message text-danger";
            lblMessage.Visible = true;
        }
    }
}