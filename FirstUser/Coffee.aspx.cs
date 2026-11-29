using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.UI;

namespace TeaMart.FirstUser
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
                LoadCoffeeCollection();
            }
        }

        private void LoadCoffeeCollection()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
                        SELECT Id, Name, Tag, Description, Price, Quantity, New_Price, ImageUrl
                        FROM dbo.Coffee
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptCoffeeCollection.DataSource = dt;
                            rptCoffeeCollection.DataBind();
                            phNoCoffee.Visible = false;
                        }
                        else
                        {
                            rptCoffeeCollection.DataSource = null;
                            rptCoffeeCollection.DataBind();
                            phNoCoffee.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblStatus.Text = "Error loading coffee collection: " + Server.HtmlEncode(ex.Message);
                phNoCoffee.Visible = true;
            }
        }

        protected List<string> GetTags(object tagObj)
        {
            if (tagObj == null || tagObj == DBNull.Value || string.IsNullOrWhiteSpace(tagObj.ToString()))
            {
                return new List<string> { "Artisanal" };
            }

            return tagObj.ToString()
                .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(t => t.Trim())
                .Where(t => !string.IsNullOrEmpty(t))
                .ToList();
        }

        protected string GetImageUrl(object imageObj)
        {
            if (imageObj == null || imageObj == DBNull.Value || string.IsNullOrWhiteSpace(imageObj.ToString()))
            {
                return ResolveUrl("~/images/C1.jpg");
            }

            string path = imageObj.ToString().Trim();

            if (path.StartsWith("~/", StringComparison.Ordinal) ||
                path.StartsWith("/", StringComparison.Ordinal) ||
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
            if (int.TryParse(qtyObj.ToString().Trim(), out qty))
            {
                return qty > 0 ? qty : 0;
            }

            return 0;
        }

        protected bool HasDiscount(object priceObj, object newPriceObj)
        {
            decimal oldPrice = ParseDecimal(priceObj);
            decimal newPrice = ParseDecimal(newPriceObj);
            return newPrice > 0 && oldPrice > newPrice;
        }

        protected string GetDisplayPrice(object priceObj, object newPriceObj)
        {
            decimal newPrice = ParseDecimal(newPriceObj);
            decimal effectivePrice = newPrice > 0 ? newPrice : ParseDecimal(priceObj);
            return effectivePrice.ToString("0.00", CultureInfo.InvariantCulture);
        }

        protected string FormatAmount(object amountObj)
        {
            return ParseDecimal(amountObj).ToString("0.00", CultureInfo.InvariantCulture);
        }

        private decimal ParseDecimal(object val)
        {
            if (val == null || val == DBNull.Value)
                return 0m;

            decimal result;
            if (decimal.TryParse(val.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out result))
                return result;

            return 0m;
        }

        protected string EscapeJs(object val)
        {
            if (val == null || val == DBNull.Value)
                return string.Empty;

            return HttpUtility.JavaScriptStringEncode(val.ToString().Trim());
        }
    }
}