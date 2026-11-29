using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.Admin
{
    public partial class Coffee : System.Web.UI.Page
    {
        private const int MaxImageSizeBytes = 20 * 1024 * 1024; // 20 MB reference limit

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
                BindCoffeeData();
            }
        }

        private void BindCoffeeData()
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

                        SELECT 
                            Id, 
                            Name, 
                            Description, 
                            Price AS OriginalPrice,
                            New_Price,
                            COALESCE(NULLIF(New_Price, 0), Price) AS Price, 
                            Quantity, 
                            ImageUrl 
                        FROM dbo.Coffee 
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptCoffee.DataSource = dt;
                            rptCoffee.DataBind();
                            pnlNoData.Visible = false;
                        }
                        else
                        {
                            rptCoffee.DataSource = null;
                            rptCoffee.DataBind();
                            pnlNoData.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                pnlNoData.Visible = true;
                ShowMessage("Error loading coffee list: " + ex.Message, false);
            }
        }

        protected void rptCoffee_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteCoffee")
            {
                int id;
                if (int.TryParse(Convert.ToString(e.CommandArgument), out id))
                {
                    DeleteCoffeeItem(id);
                }
            }
        }

        private void DeleteCoffeeItem(int id)
        {
            try
            {
                string imagePath = "";

                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    using (SqlCommand getImgCmd = new SqlCommand("SELECT ImageUrl FROM dbo.Coffee WHERE Id = @Id", con))
                    {
                        getImgCmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                        object result = getImgCmd.ExecuteScalar();
                        if (result != null && result != DBNull.Value)
                        {
                            imagePath = result.ToString().Trim();
                        }
                    }

                    using (SqlCommand delCmd = new SqlCommand("DELETE FROM dbo.Coffee WHERE Id = @Id", con))
                    {
                        delCmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                        int rowsAffected = delCmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            if (!string.IsNullOrEmpty(imagePath))
                            {
                                string virtualPath = imagePath.StartsWith("~/") ? imagePath : "~/images/" + imagePath.TrimStart('/');
                                string fullPath = Server.MapPath(virtualPath);
                                if (File.Exists(fullPath))
                                {
                                    File.Delete(fullPath);
                                }
                            }

                            ShowMessage("Coffee deleted successfully.", true);
                        }
                        else
                        {
                            ShowMessage("Coffee item not found.", false);
                        }
                    }
                }

                BindCoffeeData();
            }
            catch (Exception ex)
            {
                ShowMessage("Error deleting coffee: " + ex.Message, false);
            }
        }

        protected string GetImageUrl(object imageObj)
        {
            if (imageObj == null || imageObj == DBNull.Value || string.IsNullOrWhiteSpace(imageObj.ToString()))
            {
                return ResolveUrl("~/images/no-image.png");
            }

            string path = imageObj.ToString().Trim();
            if (path.StartsWith("~/") || path.StartsWith("/") ||
                path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                return ResolveUrl(path);
            }

            return ResolveUrl("~/images/" + path);
        }

        protected string FormatPrice(object value)
        {
            if (value == null || value == DBNull.Value)
                return "0";

            decimal price;
            if (decimal.TryParse(value.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out price))
            {
                return price.ToString("0.##", CultureInfo.InvariantCulture);
            }

            return value.ToString().Trim();
        }

        protected bool HasOffer(object originalPriceObj, object newPriceObj)
        {
            if (originalPriceObj == null || originalPriceObj == DBNull.Value ||
                newPriceObj == null || newPriceObj == DBNull.Value)
                return false;

            decimal origPrice, newPrice;
            if (decimal.TryParse(originalPriceObj.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out origPrice) &&
                decimal.TryParse(newPriceObj.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out newPrice))
            {
                return newPrice > 0m && newPrice < origPrice;
            }

            return false;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.CssClass = isSuccess ? "status-msg status-success" : "status-msg status-error";
            lblMsg.Visible = true;
        }
    }
}