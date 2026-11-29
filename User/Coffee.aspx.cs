using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.User
{
    public partial class Coffee : System.Web.UI.Page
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
                LoadCoffeeData();
            }
        }

        private void LoadCoffeeData()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
                        IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                        END;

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
                            c.Id, 
                            c.Name, 
                            c.Tag, 
                            c.Description, 
                            c.Price, 
                            c.Quantity, 
                            c.New_Price, 
                            c.ImageUrl,
                            ISNULL(rev.AvgRating, 0) AS AvgRating,
                            ISNULL(rev.TotalReviews, 0) AS TotalReviews
                        FROM dbo.Coffee c
                        OUTER APPLY (
                            SELECT 
                                CAST(AVG(CAST(r.Rating AS DECIMAL(10, 2))) AS DECIMAL(3, 1)) AS AvgRating,
                                COUNT(r.Id) AS TotalReviews
                            FROM dbo.Reviews r
                            WHERE ',' + REPLACE(REPLACE(ISNULL(r.ProductName, ''), ' ,', ','), ', ', ',') + ',' 
                                  LIKE '%,' + REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(c.Name)), '[', '[[]'), '%', '[%]'), '_', '[_]') + ',%'
                        ) rev
                        ORDER BY c.Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptCoffee.DataSource = dt;
                            rptCoffee.DataBind();
                            phNoData.Visible = false;
                        }
                        else
                        {
                            rptCoffee.DataSource = null;
                            rptCoffee.DataBind();
                            phNoData.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblStatus.Text = "Error loading coffee collection: " + Server.HtmlEncode(ex.Message);
                phNoData.Visible = true;
            }
        }

        protected void rptCoffee_ItemCommand(object source, RepeaterCommandEventArgs e)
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
                ShowAlert("Invalid coffee item selected.", false);
                return;
            }

            TextBox txtQty = e.Item.FindControl("txtQty") as TextBox;
            int quantity = 1;
            if (txtQty != null)
            {
                int.TryParse(txtQty.Text.Trim(), out quantity);
            }
            if (quantity < 1) quantity = 1;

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
                        SELECT Name, ImageUrl, Price, New_Price, Quantity
                        FROM dbo.Coffee
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(productQuery, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = productId;
                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            if (!rdr.Read())
                            {
                                ShowAlert("Coffee item not found.", false);
                                return;
                            }

                            productName = rdr["Name"] != DBNull.Value ? rdr["Name"].ToString().Trim() : "Coffee Item";
                            imageUrl = rdr["ImageUrl"] != DBNull.Value ? rdr["ImageUrl"].ToString().Trim() : string.Empty;

                            decimal basePrice = ParseDecimal(rdr["Price"]);
                            decimal newPrice = ParseDecimal(rdr["New_Price"]);
                            price = (newPrice > 0m && newPrice < basePrice) ? newPrice : basePrice;

                            stockQty = GetMaxQty(rdr["Quantity"]);
                        }
                    }

                    if (stockQty <= 0)
                    {
                        ShowAlert("This item is currently out of stock.", false);
                        return;
                    }

                    if (quantity > stockQty)
                    {
                        quantity = stockQty;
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
                        int updatedQty = Math.Min(existingQty + quantity, stockQty);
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

        protected List<string> GetTags(object tagObj)
        {
            if (tagObj == null || tagObj == DBNull.Value || string.IsNullOrWhiteSpace(tagObj.ToString()))
                return new List<string> { "Artisanal" };

            return tagObj.ToString()
                .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(t => t.Trim())
                .Where(t => !string.IsNullOrEmpty(t))
                .ToList();
        }

        protected string GetImageUrl(object imageObj)
        {
            if (imageObj == null || imageObj == DBNull.Value || string.IsNullOrWhiteSpace(imageObj.ToString()))
                return ResolveUrl("~/images/C1.jpg");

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