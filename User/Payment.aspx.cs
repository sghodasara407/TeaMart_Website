using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.User
{
    public partial class Payment : System.Web.UI.Page
    {
        private const string SenderEmail = "sujalpatel8017@gmail.com";
        private const string SenderAppPassword = "ygzj iwby xqhj neax";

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
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadUserDetails(userId);
                LoadCartSummary(userId);
            }
        }

        private void LoadUserDetails(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string query = "SELECT TOP 1 * FROM dbo.Register WHERE Id = @Id";
                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;

                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            if (rdr.Read())
                            {
                                txtEmail.Text = GetFirstNonEmptyColumn(rdr, "Email", "UserEmail", "Mail");
                                txtAddress.Text = GetFirstNonEmptyColumn(rdr, "Address", "FullAddress", "StreetAddress", "City");

                                for (int i = 0; i < rdr.FieldCount; i++)
                                {
                                    string col = rdr.GetName(i).ToLowerInvariant();
                                    if (col.Contains("pin") || col.Contains("zip") || col.Contains("post"))
                                    {
                                        string val = rdr[i] != DBNull.Value ? rdr[i].ToString().Trim() : string.Empty;
                                        if (!string.IsNullOrEmpty(val))
                                        {
                                            txtPincode.Text = val;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }

                    if (string.IsNullOrWhiteSpace(txtPincode.Text) || string.IsNullOrWhiteSpace(txtAddress.Text))
                    {
                        const string lastOrderSql = @"
                            SELECT TOP 1 address, pincode
                            FROM dbo.Orders
                            WHERE user_id = @UserId OR email = @Email
                            ORDER BY id DESC";

                        using (SqlCommand ordCmd = new SqlCommand(lastOrderSql, con))
                        {
                            ordCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            ordCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = txtEmail.Text.Trim();
                            using (SqlDataReader ordRdr = ordCmd.ExecuteReader())
                            {
                                if (ordRdr.Read())
                                {
                                    if (string.IsNullOrWhiteSpace(txtAddress.Text) && ordRdr["address"] != DBNull.Value)
                                        txtAddress.Text = ordRdr["address"].ToString().Trim();

                                    if (string.IsNullOrWhiteSpace(txtPincode.Text) && ordRdr["pincode"] != DBNull.Value)
                                        txtPincode.Text = ordRdr["pincode"].ToString().Trim();
                                }
                            }
                        }
                    }
                }
            }
            catch
            {
                if (Session["UserEmail"] != null)
                    txtEmail.Text = Session["UserEmail"].ToString();
                else if (Session["Email"] != null)
                    txtEmail.Text = Session["Email"].ToString();
            }
        }

        private string GetFirstNonEmptyColumn(SqlDataReader rdr, params string[] possibleNames)
        {
            foreach (string colName in possibleNames)
            {
                for (int i = 0; i < rdr.FieldCount; i++)
                {
                    if (rdr.GetName(i).Equals(colName, StringComparison.OrdinalIgnoreCase))
                    {
                        string val = rdr[i] != DBNull.Value ? rdr[i].ToString().Trim() : string.Empty;
                        if (!string.IsNullOrEmpty(val))
                            return val;
                    }
                }
            }
            return string.Empty;
        }

        private void LoadCartSummary(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
                        SELECT CartId, ProductId, ProductName, Price, Quantity, TotalPrice
                        FROM dbo.Cart
                        WHERE UserId = @UserId
                        ORDER BY CartId DESC";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            DataTable dt = new DataTable();
                            da.Fill(dt);

                            if (dt.Rows.Count == 0)
                            {
                                Response.Redirect("~/User/Cart.aspx", false);
                                Context.ApplicationInstance.CompleteRequest();
                                return;
                            }

                            rptOrderSummary.DataSource = dt;
                            rptOrderSummary.DataBind();

                            decimal grandTotal = 0m;
                            int totalQty = 0;

                            foreach (DataRow row in dt.Rows)
                            {
                                decimal price = row["Price"] != DBNull.Value ? Convert.ToDecimal(row["Price"]) : 0m;
                                int qty = row["Quantity"] != DBNull.Value ? Convert.ToInt32(row["Quantity"]) : 1;
                                decimal lineTotal = row["TotalPrice"] != DBNull.Value
                                    ? Convert.ToDecimal(row["TotalPrice"])
                                    : price * qty;

                                grandTotal += lineTotal;
                                totalQty += qty;
                            }

                            litItemCount.Text = totalQty.ToString(CultureInfo.InvariantCulture);
                            txtTotalPayment.Text = grandTotal.ToString("0.00", CultureInfo.InvariantCulture);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Error loading cart summary: " + ex.Message, false);
            }
        }

        protected void btnPlaceOrder_Click(object sender, EventArgs e)
        {
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            string email = txtEmail.Text.Trim();
            string address = txtAddress.Text.Trim();
            string pincode = txtPincode.Text.Trim();
            string reviewText = txtReview.Text.Trim();

            int rating = 5;
            int.TryParse(hfRating.Value, out rating);
            if (rating < 1 || rating > 5) rating = 5;

            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(address) || string.IsNullOrWhiteSpace(pincode))
            {
                ShowAlert("Please fill in Email, Address, and Pincode before placing the order.", false);
                return;
            }

            try
            {
                List<string> productNames = new List<string>();
                List<string> quantities = new List<string>();
                List<string> prices = new List<string>();
                decimal totalPayment = 0m;

                string joinedProducts = string.Empty;
                string joinedQty = string.Empty;
                string joinedPrices = string.Empty;

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    // 1. Fetch Cart items for logged-in user
                    const string cartSql = @"
                        SELECT ProductId, ProductName, Price, Quantity, TotalPrice
                        FROM dbo.Cart
                        WHERE UserId = @UserId
                        ORDER BY CartId ASC";

                    using (SqlCommand cartCmd = new SqlCommand(cartSql, con))
                    {
                        cartCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        using (SqlDataReader rdr = cartCmd.ExecuteReader())
                        {
                            while (rdr.Read())
                            {
                                string pName = rdr["ProductName"] != DBNull.Value ? rdr["ProductName"].ToString().Trim() : "Item";
                                int qty = rdr["Quantity"] != DBNull.Value ? Convert.ToInt32(rdr["Quantity"]) : 1;
                                decimal unitPrice = rdr["Price"] != DBNull.Value ? Convert.ToDecimal(rdr["Price"]) : 0m;
                                decimal lineTotal = rdr["TotalPrice"] != DBNull.Value
                                    ? Convert.ToDecimal(rdr["TotalPrice"])
                                    : unitPrice * qty;

                                productNames.Add(pName);
                                quantities.Add(qty.ToString(CultureInfo.InvariantCulture));
                                prices.Add(unitPrice.ToString("0.00", CultureInfo.InvariantCulture));
                                totalPayment += lineTotal;
                            }
                        }
                    }

                    if (productNames.Count == 0)
                    {
                        ShowAlert("Your cart is empty.", false);
                        return;
                    }

                    joinedProducts = string.Join(", ", productNames);
                    joinedQty = string.Join(", ", quantities);
                    joinedPrices = string.Join(", ", prices);

                    // 2. Insert into dbo.Orders
                    const string insertOrderSql = @"
                        INSERT INTO dbo.Orders
                            (user_id, email, address, pincode, total_payment, status, products_name, quantity, price, created_at)
                        VALUES
                            (@user_id, @email, @address, @pincode, @total_payment, @status, @products_name, @quantity, @price, GETDATE())";

                    using (SqlCommand orderCmd = new SqlCommand(insertOrderSql, con))
                    {
                        orderCmd.Parameters.Add("@user_id", SqlDbType.Int).Value = userId;
                        orderCmd.Parameters.Add("@email", SqlDbType.NVarChar, 255).Value = email;
                        orderCmd.Parameters.Add("@address", SqlDbType.NVarChar, 255).Value = address;
                        orderCmd.Parameters.Add("@pincode", SqlDbType.NVarChar, 255).Value = pincode;
                        orderCmd.Parameters.Add("@total_payment", SqlDbType.Decimal).Value = totalPayment;
                        orderCmd.Parameters.Add("@status", SqlDbType.NVarChar, 255).Value = "Pending";
                        orderCmd.Parameters.Add("@products_name", SqlDbType.NVarChar, -1).Value = joinedProducts;
                        orderCmd.Parameters.Add("@quantity", SqlDbType.NVarChar, -1).Value = joinedQty;
                        orderCmd.Parameters.Add("@price", SqlDbType.NVarChar, -1).Value = joinedPrices;

                        orderCmd.ExecuteNonQuery();
                    }

                    // 3. Update Address & Pincode in dbo.Register
                    try
                    {
                        using (SqlCommand upReg = new SqlCommand("UPDATE dbo.Register SET Address = @Address, Pincode = @Pincode WHERE Id = @Id", con))
                        {
                            upReg.Parameters.Add("@Address", SqlDbType.NVarChar, 255).Value = address;
                            upReg.Parameters.Add("@Pincode", SqlDbType.NVarChar, 50).Value = pincode;
                            upReg.Parameters.Add("@Id", SqlDbType.Int).Value = userId;
                            upReg.ExecuteNonQuery();
                        }
                    }
                    catch { }

                    // 4. Save Review in dbo.Reviews
                    const string ensureReviewSql = @"
                        IF OBJECT_ID('dbo.Reviews', 'U') IS NULL
                        BEGIN
                            CREATE TABLE [dbo].[Reviews] (
                                [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
                                [UserId] INT NOT NULL,
                                [UserEmail] NVARCHAR(255) NOT NULL,
                                [ProductName] NVARCHAR(MAX) NULL,
                                [Rating] INT NOT NULL,
                                [ReviewText] NVARCHAR(MAX) NULL,
                                [Created_at] DATETIME DEFAULT (GETDATE()) NULL
                            );
                        END;
                        INSERT INTO dbo.Reviews (UserId, UserEmail, ProductName, Rating, ReviewText, Created_at)
                        VALUES (@UserId, @UserEmail, @ProductName, @Rating, @ReviewText, GETDATE());";

                    using (SqlCommand revCmd = new SqlCommand(ensureReviewSql, con))
                    {
                        revCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        revCmd.Parameters.Add("@UserEmail", SqlDbType.NVarChar, 255).Value = email;
                        revCmd.Parameters.Add("@ProductName", SqlDbType.NVarChar, -1).Value = joinedProducts;
                        revCmd.Parameters.Add("@Rating", SqlDbType.Int).Value = rating;
                        revCmd.Parameters.Add("@ReviewText", SqlDbType.NVarChar, -1).Value =
                            string.IsNullOrEmpty(reviewText) ? (object)DBNull.Value : reviewText;

                        revCmd.ExecuteNonQuery();
                    }

                    // 5. Safely Update Overall Average Rating using dynamic SQL so missing columns never throw compile errors
                    foreach (string itemName in productNames)
                    {
                        const string updateAvgRatingSql = @"
                            DECLARE @AvgVal INT = (
                                SELECT ISNULL(CAST(ROUND(AVG(CAST(Rating AS DECIMAL(10, 2))), 0) AS INT), 0)
                                FROM dbo.Reviews
                                WHERE ',' + REPLACE(REPLACE(ISNULL(ProductName, ''), ' ,', ','), ', ', ',') + ',' 
                                      LIKE '%,' + REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(@Name)), '[', '[[]'), '%', '[%]'), '_', '[_]') + ',%'
                            );

                            IF COL_LENGTH('dbo.Tea', 'Ratings') IS NOT NULL
                            BEGIN
                                EXEC sp_executesql
                                    N'UPDATE dbo.Tea SET Ratings = @Avg WHERE LTRIM(RTRIM(Name)) = LTRIM(RTRIM(@ProdName))',
                                    N'@Avg INT, @ProdName NVARCHAR(1000)',
                                    @Avg = @AvgVal, @ProdName = @Name;
                            END;

                            IF COL_LENGTH('dbo.Coffee', 'Ratings') IS NOT NULL
                            BEGIN
                                EXEC sp_executesql
                                    N'UPDATE dbo.Coffee SET Ratings = @Avg WHERE LTRIM(RTRIM(Name)) = LTRIM(RTRIM(@ProdName))',
                                    N'@Avg INT, @ProdName NVARCHAR(1000)',
                                    @Avg = @AvgVal, @ProdName = @Name;
                            END;";

                        using (SqlCommand rateCmd = new SqlCommand(updateAvgRatingSql, con))
                        {
                            rateCmd.Parameters.Add("@Name", SqlDbType.NVarChar, 1000).Value = itemName;
                            rateCmd.ExecuteNonQuery();
                        }
                    }

                    // 6. Clear user's Cart
                    const string clearCartSql = "DELETE FROM dbo.Cart WHERE UserId = @UserId";
                    using (SqlCommand clearCmd = new SqlCommand(clearCartSql, con))
                    {
                        clearCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        clearCmd.ExecuteNonQuery();
                    }
                }

                // 7. Send Order Confirmation Email
                SendOrderConfirmationEmail(email, joinedProducts, joinedQty, totalPayment, address, pincode);

                string script = "alert('Order placed successfully with Cash on Delivery! Thank you for your review.'); window.location='Home.aspx';";
                ScriptManager.RegisterStartupScript(this, GetType(), "OrderSuccess", script, true);
            }
            catch (Exception ex)
            {
                ShowAlert("Could not place order: " + ex.Message, false);
            }
        }

        private void SendOrderConfirmationEmail(string toEmail, string products, string quantities, decimal totalAmount, string address, string pincode)
        {
            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                StringBuilder body = new StringBuilder();
                body.AppendLine("<div style='font-family:Arial,sans-serif;max-width:560px;margin:auto;border:1px solid #e2e8f0;border-radius:10px;padding:24px;'>");
                body.AppendLine("<h2 style='color:#174226;margin-top:0;'>Order Confirmed - TeaMart</h2>");
                body.AppendLine("<p>Thank you for shopping with <strong>TeaMart</strong>! Your Cash on Delivery order has been placed successfully.</p>");
                body.AppendLine("<hr style='border:none;border-top:1px solid #e2e8f0;' />");
                body.AppendLine("<p><strong>Products:</strong> " + Server.HtmlEncode(products) + "</p>");
                body.AppendLine("<p><strong>Quantities:</strong> " + Server.HtmlEncode(quantities) + "</p>");
                body.AppendLine("<p><strong>Total Payment:</strong> &#8377;" + totalAmount.ToString("0.00", CultureInfo.InvariantCulture) + " (Cash on Delivery)</p>");
                body.AppendLine("<p><strong>Delivery Address:</strong> " + Server.HtmlEncode(address) + " - " + Server.HtmlEncode(pincode) + "</p>");
                body.AppendLine("<hr style='border:none;border-top:1px solid #e2e8f0;' />");
                body.AppendLine("<p style='font-size:12px;color:#64748b;'>We will notify you once your order is dispatched.</p>");
                body.AppendLine("</div>");

                using (MailMessage mail = new MailMessage())
                {
                    mail.From = new MailAddress(SenderEmail, "TeaMart");
                    mail.To.Add(toEmail);
                    mail.Subject = "TeaMart Order Confirmation - Cash on Delivery";
                    mail.Body = body.ToString();
                    mail.IsBodyHtml = true;

                    using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                    {
                        smtp.EnableSsl = true;
                        smtp.UseDefaultCredentials = false;
                        smtp.Credentials = new NetworkCredential(SenderEmail, SenderAppPassword.Replace(" ", ""));
                        smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                        smtp.Timeout = 20000;
                        smtp.Send(mail);
                    }
                }
            }
            catch
            {
            }
        }

        private int GetLoggedInUserId()
        {
            if (Session["UserId"] != null)
            {
                int uid;
                if (int.TryParse(Session["UserId"].ToString(), out uid) && uid > 0)
                    return uid;
            }

            string email = null;
            if (Session["UserEmail"] != null) email = Session["UserEmail"].ToString().Trim();
            else if (Session["Email"] != null) email = Session["Email"].ToString().Trim();

            if (!string.IsNullOrEmpty(email))
            {
                try
                {
                    using (SqlConnection con = new SqlConnection(GetConnectionString()))
                    {
                        const string q = "SELECT TOP 1 Id FROM dbo.Register WHERE Email = @Email";
                        using (SqlCommand cmd = new SqlCommand(q, con))
                        {
                            cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                            con.Open();
                            object res = cmd.ExecuteScalar();
                            if (res != null && res != DBNull.Value)
                            {
                                int uid = Convert.ToInt32(res);
                                Session["UserId"] = uid;
                                return uid;
                            }
                        }
                    }
                }
                catch { }
            }

            return 0;
        }

        protected string FormatAmount(object amountObj)
        {
            if (amountObj == null || amountObj == DBNull.Value)
                return "0.00";

            decimal val;
            if (decimal.TryParse(amountObj.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out val))
                return val.ToString("0.00", CultureInfo.InvariantCulture);

            return "0.00";
        }

        private Label FindAlertLabel(Control root, params string[] ids)
        {
            if (root == null) return null;

            foreach (string id in ids)
            {
                Control found = root.FindControl(id);
                Label lbl = found as Label;
                if (lbl != null)
                    return lbl;
            }

            foreach (Control child in root.Controls)
            {
                Label nested = FindAlertLabel(child, ids);
                if (nested != null)
                    return nested;
            }

            return null;
        }

        private void ShowAlert(string message, bool isSuccess)
        {
            Label alertLabel = FindAlertLabel(this.Page, "lblAlert", "lblMsg", "lblStatus", "lblMessage");
            if (alertLabel != null)
            {
                alertLabel.Text = Server.HtmlEncode(message);
                alertLabel.CssClass = isSuccess ? "alert-msg alert-success" : "alert-msg alert-error";
                alertLabel.Visible = true;
            }
            else
            {
                string safeJs = message.Replace("\\", "\\\\").Replace("'", "\\'").Replace("\r", "").Replace("\n", " ");
                ScriptManager.RegisterStartupScript(this, GetType(), "PaymentAlert", "alert('" + safeJs + "');", true);
            }
        }
    }
}