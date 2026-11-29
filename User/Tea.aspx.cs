using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.User
{
    public partial class Tea : System.Web.UI.Page
    {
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
                LoadTeaData();
            }
        }

        private void LoadTeaData()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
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

                        SELECT 
                            t.Id, 
                            t.Image, 
                            t.Name, 
                            t.Description, 
                            t.Price, 
                            t.qty, 
                            t.Ratings, 
                            t.New_Price,
                            ISNULL(rev.AvgRating, 0) AS AvgRating,
                            ISNULL(rev.TotalReviews, 0) AS TotalReviews
                        FROM dbo.Tea t
                        OUTER APPLY (
                            SELECT 
                                CAST(AVG(CAST(r.Rating AS DECIMAL(10, 2))) AS DECIMAL(3, 1)) AS AvgRating,
                                COUNT(r.Id) AS TotalReviews
                            FROM dbo.Reviews r
                            WHERE ',' + REPLACE(REPLACE(ISNULL(r.ProductName, ''), ' ,', ','), ', ', ',') + ',' 
                                  LIKE '%,' + REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(t.Name)), '[', '[[]'), '%', '[%]'), '_', '[_]') + ',%'
                        ) rev
                        ORDER BY t.Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptTea.DataSource = dt;
                            rptTea.DataBind();
                            phNoData.Visible = false;
                        }
                        else
                        {
                            rptTea.DataSource = null;
                            rptTea.DataBind();
                            phNoData.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblStatus.Text = "Error loading tea collection: " + Server.HtmlEncode(ex.Message);
                phNoData.Visible = true;
            }
        }

        protected void rptTea_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName != "AddToCart")
                return;

            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            int productId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out productId) || productId <= 0)
            {
                ShowAlert("Invalid product selected.", false);
                return;
            }

            // Read exact quantity from HiddenField / TextBox / Request.Form
            int quantity = 1;
            HiddenField hfQty = e.Item.FindControl("hfQty") as HiddenField;
            TextBox txtQty = e.Item.FindControl("txtQty") as TextBox;

            if (hfQty != null && !string.IsNullOrWhiteSpace(Request.Form[hfQty.UniqueID]))
            {
                int.TryParse(Request.Form[hfQty.UniqueID].Trim(), out quantity);
            }
            else if (txtQty != null && !string.IsNullOrWhiteSpace(Request.Form[txtQty.UniqueID]))
            {
                int.TryParse(Request.Form[txtQty.UniqueID].Trim(), out quantity);
            }
            else if (txtQty != null)
            {
                int.TryParse(txtQty.Text.Trim(), out quantity);
            }

            if (quantity < 1) quantity = 1;
            if (quantity > 99) quantity = 99;

            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    string productName = null;
                    string imageUrl = null;
                    decimal price = 0m;
                    int stockQty = 0;

                    const string productQuery = @"
                        SELECT Name, Image, Price, New_Price, qty
                        FROM dbo.Tea
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(productQuery, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = productId;
                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            if (!rdr.Read())
                            {
                                ShowAlert("Tea item not found.", false);
                                return;
                            }

                            productName = rdr["Name"] != DBNull.Value ? rdr["Name"].ToString().Trim() : "Tea Item";
                            imageUrl = rdr["Image"] != DBNull.Value ? rdr["Image"].ToString().Trim() : string.Empty;

                            decimal basePrice = ParseDecimal(rdr["Price"]);
                            decimal newPrice = ParseDecimal(rdr["New_Price"]);
                            price = (newPrice > 0m && newPrice < basePrice) ? newPrice : basePrice;

                            stockQty = GetMaxQty(rdr["qty"]);
                        }
                    }

                    if (stockQty <= 0)
                    {
                        ShowAlert("This item is currently out of stock.", false);
                        return;
                    }

                    int maxAllowed = stockQty > 1 ? stockQty : 99;
                    if (quantity > maxAllowed)
                    {
                        quantity = maxAllowed;
                    }

                    int existingCartId = 0;
                    int existingQty = 0;

                    const string checkQuery = @"
                        SELECT TOP 1 CartId, Quantity
                        FROM dbo.Cart
                        WHERE UserId = @UserId AND ProductName = @ProductName";

                    using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                    {
                        checkCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                        checkCmd.Parameters.Add("@ProductName", SqlDbType.NVarChar, 150).Value = productName;

                        using (SqlDataReader rdr = checkCmd.ExecuteReader())
                        {
                            if (rdr.Read())
                            {
                                existingCartId = Convert.ToInt32(rdr["CartId"]);
                                existingQty = Convert.ToInt32(rdr["Quantity"]);
                            }
                        }
                    }

                    if (existingCartId > 0)
                    {
                        int updatedQty = Math.Min(existingQty + quantity, maxAllowed);
                        const string updateQuery = @"
                            UPDATE dbo.Cart
                            SET Quantity = @Quantity, Price = @Price, ImageUrl = @ImageUrl
                            WHERE CartId = @CartId AND UserId = @UserId";

                        using (SqlCommand upCmd = new SqlCommand(updateQuery, con))
                        {
                            upCmd.Parameters.Add("@Quantity", SqlDbType.Int).Value = updatedQty;
                            upCmd.Parameters.Add("@Price", SqlDbType.Decimal).Value = price;
                            upCmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 500).Value =
                                string.IsNullOrEmpty(imageUrl) ? (object)DBNull.Value : imageUrl;
                            upCmd.Parameters.Add("@CartId", SqlDbType.Int).Value = existingCartId;
                            upCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            upCmd.ExecuteNonQuery();
                        }
                    }
                    else
                    {
                        const string insertQuery = @"
                            INSERT INTO dbo.Cart (UserId, ProductId, ProductName, ImageUrl, Price, Quantity)
                            VALUES (@UserId, @ProductId, @ProductName, @ImageUrl, @Price, @Quantity)";

                        using (SqlCommand insCmd = new SqlCommand(insertQuery, con))
                        {
                            insCmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            insCmd.Parameters.Add("@ProductId", SqlDbType.Int).Value = productId;
                            insCmd.Parameters.Add("@ProductName", SqlDbType.NVarChar, 150).Value = productName;
                            insCmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 500).Value =
                                string.IsNullOrEmpty(imageUrl) ? (object)DBNull.Value : imageUrl;
                            insCmd.Parameters.Add("@Price", SqlDbType.Decimal).Value = price;
                            insCmd.Parameters.Add("@Quantity", SqlDbType.Int).Value = quantity;
                            insCmd.ExecuteNonQuery();
                        }
                    }

                    // Reset stepper back to 1 after adding
                    if (txtQty != null) txtQty.Text = "1";
                    if (hfQty != null) hfQty.Value = "1";

                    ShowAlert(productName + " (" + quantity + ") added to your cart!", true);
                }
            }
            catch (Exception ex)
            {
                ShowAlert("Could not add to cart: " + ex.Message, false);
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

        private void ShowAlert(string message, bool isSuccess)
        {
            lblCartAlert.Text = Server.HtmlEncode(message);
            lblCartAlert.CssClass = isSuccess ? "status-banner status-success" : "status-banner status-error";
            lblCartAlert.Visible = true;
        }

        protected string GetImageUrl(object imageObj)
        {
            if (imageObj == null || imageObj == DBNull.Value || string.IsNullOrWhiteSpace(imageObj.ToString()))
                return ResolveUrl("~/images/T1.jpg");

            string path = imageObj.ToString().Trim();
            if (path.StartsWith("~/") || path.StartsWith("/") ||
                path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                return ResolveUrl(path);
            }

            return ResolveUrl("~/images/" + path);
        }

        protected bool IsInStock(object qtyObj)
        {
            return GetMaxQty(qtyObj) > 0;
        }

        protected int GetMaxQty(object qtyObj)
        {
            if (qtyObj == null || qtyObj == DBNull.Value)
                return 0;

            int qty;
            return int.TryParse(qtyObj.ToString().Trim(), out qty) && qty > 0 ? qty : 0;
        }

        protected bool HasRating(object ratingObj)
        {
            if (ratingObj == null || ratingObj == DBNull.Value)
                return false;

            int rating;
            return int.TryParse(ratingObj.ToString().Trim(), out rating) && rating > 0;
        }

        protected bool HasDiscount(object priceObj, object newPriceObj)
        {
            decimal oldPrice = ParseDecimal(priceObj);
            decimal newPrice = ParseDecimal(newPriceObj);
            return newPrice > 0m && oldPrice > newPrice;
        }

        protected int GetDiscountPercent(object priceObj, object newPriceObj)
        {
            decimal oldPrice = ParseDecimal(priceObj);
            decimal newPrice = ParseDecimal(newPriceObj);
            if (oldPrice <= 0m || newPrice <= 0m || newPrice >= oldPrice)
                return 0;

            int pct = (int)Math.Round(((oldPrice - newPrice) / oldPrice) * 100m, MidpointRounding.AwayFromZero);
            return Math.Max(1, Math.Min(99, pct));
        }

        protected string GetDisplayPrice(object priceObj, object newPriceObj)
        {
            decimal oldPrice = ParseDecimal(priceObj);
            decimal newPrice = ParseDecimal(newPriceObj);
            decimal effective = (newPrice > 0m && newPrice < oldPrice) ? newPrice : oldPrice;
            return effective.ToString("0.00", CultureInfo.InvariantCulture);
        }

        protected string FormatAmount(object amountObj)
        {
            return ParseDecimal(amountObj).ToString("0.00", CultureInfo.InvariantCulture);
        }

        protected string GetRatingStarsHtml(object avgRatingObj)
        {
            decimal avg = ParseDecimal(avgRatingObj);
            int filledStars = (int)Math.Round(avg, MidpointRounding.AwayFromZero);
            if (filledStars < 0) filledStars = 0;
            if (filledStars > 5) filledStars = 5;

            StringBuilder sb = new StringBuilder();
            for (int i = 1; i <= 5; i++)
            {
                if (i <= filledStars)
                    sb.Append("<span style='color:#f59e0b;'>&#9733;</span>");
                else
                    sb.Append("<span style='color:#cbd5e1;'>&#9733;</span>");
            }
            return sb.ToString();
        }

        protected string GetRatingText(object avgRatingObj, object totalReviewsObj)
        {
            decimal avg = ParseDecimal(avgRatingObj);
            int count = 0;
            if (totalReviewsObj != null && totalReviewsObj != DBNull.Value)
            {
                int.TryParse(totalReviewsObj.ToString().Trim(), out count);
            }

            if (count <= 0)
                return "No ratings yet";

            return string.Format(CultureInfo.InvariantCulture, "{0:0.0} ({1} {2})", avg, count, count == 1 ? "review" : "reviews");
        }

        private decimal ParseDecimal(object val)
        {
            if (val == null || val == DBNull.Value)
                return 0m;

            decimal result;
            return decimal.TryParse(val.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out result) ? result : 0m;
        }
    }
}