using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.User
{
    public partial class Cart : System.Web.UI.Page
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
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                BindCartData(userId);
            }
        }

        private void BindCartData(int userId)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
                        SELECT CartId, UserId, ProductId, ProductName, ImageUrl, Price, Quantity, TotalPrice, Created_at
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

                            if (dt.Rows.Count > 0)
                            {
                                rptCart.DataSource = dt;
                                rptCart.DataBind();

                                decimal subtotal = 0m;
                                int totalItems = 0;

                                foreach (DataRow row in dt.Rows)
                                {
                                    decimal price = row["Price"] != DBNull.Value ? Convert.ToDecimal(row["Price"]) : 0m;
                                    int qty = row["Quantity"] != DBNull.Value ? Convert.ToInt32(row["Quantity"]) : 1;
                                    decimal lineTotal = row["TotalPrice"] != DBNull.Value
                                        ? Convert.ToDecimal(row["TotalPrice"])
                                        : price * qty;

                                    subtotal += lineTotal;
                                    totalItems += qty;
                                }

                                litSubtotal.Text = subtotal.ToString("0.00", CultureInfo.InvariantCulture);
                                litItemCount.Text = totalItems.ToString(CultureInfo.InvariantCulture);

                                pnlCartItems.Visible = true;
                                pnlEmptyCart.Visible = false;
                            }
                            else
                            {
                                rptCart.DataSource = null;
                                rptCart.DataBind();
                                pnlCartItems.Visible = false;
                                pnlEmptyCart.Visible = true;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                pnlCartItems.Visible = false;
                pnlEmptyCart.Visible = true;
                ShowMsg("Error loading cart data: " + ex.Message, false);
            }
        }

        protected void rptCart_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            int cartId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out cartId) || cartId <= 0)
                return;

            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    if (e.CommandName == "IncreaseQty")
                    {
                        const string incSql = @"
                            UPDATE dbo.Cart
                            SET Quantity = Quantity + 1
                            WHERE CartId = @CartId AND UserId = @UserId AND Quantity < 99";

                        using (SqlCommand cmd = new SqlCommand(incSql, con))
                        {
                            cmd.Parameters.Add("@CartId", SqlDbType.Int).Value = cartId;
                            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            cmd.ExecuteNonQuery();
                        }
                    }
                    else if (e.CommandName == "DecreaseQty")
                    {
                        const string decSql = @"
                            UPDATE dbo.Cart
                            SET Quantity = Quantity - 1
                            WHERE CartId = @CartId AND UserId = @UserId AND Quantity > 1";

                        using (SqlCommand cmd = new SqlCommand(decSql, con))
                        {
                            cmd.Parameters.Add("@CartId", SqlDbType.Int).Value = cartId;
                            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            cmd.ExecuteNonQuery();
                        }
                    }
                    else if (e.CommandName == "RemoveItem")
                    {
                        const string delSql = @"
                            DELETE FROM dbo.Cart
                            WHERE CartId = @CartId AND UserId = @UserId";

                        using (SqlCommand cmd = new SqlCommand(delSql, con))
                        {
                            cmd.Parameters.Add("@CartId", SqlDbType.Int).Value = cartId;
                            cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                            cmd.ExecuteNonQuery();
                        }

                        ShowMsg("Item removed from your cart.", true);
                    }
                }

                BindCartData(userId);
            }
            catch (Exception ex)
            {
                ShowMsg("Could not update cart: " + ex.Message, false);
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

        protected string FormatAmount(object amountObj)
        {
            if (amountObj == null || amountObj == DBNull.Value)
                return "0.00";

            decimal val;
            if (decimal.TryParse(amountObj.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out val))
                return val.ToString("0.00", CultureInfo.InvariantCulture);

            return "0.00";
        }

        protected string FormatDate(object dateObj)
        {
            if (dateObj == null || dateObj == DBNull.Value)
                return "Today";

            DateTime dt;
            if (DateTime.TryParse(dateObj.ToString(), out dt))
                return dt.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);

            return string.Empty;
        }

        private void ShowMsg(string message, bool isSuccess)
        {
            lblCartMsg.Text = Server.HtmlEncode(message);
            lblCartMsg.CssClass = isSuccess ? "status-banner status-success" : "status-banner status-error";
            lblCartMsg.Visible = true;
        }
    }
}