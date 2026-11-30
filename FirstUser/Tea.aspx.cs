using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class Tea : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadTeaCollection();
            }
        }

        private void LoadTeaCollection()
        {
            ConnectionStringSettings connSettings = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (connSettings == null || string.IsNullOrWhiteSpace(connSettings.ConnectionString))
            {
                lblStatus.Text = "Database connection 'TeaMartDB' is not configured in Web.config.";
                phNoTea.Visible = true;
                return;
            }

            try
            {
                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    const string query = @"
                        SELECT Id, Image, Name, Description, Price, qty, Ratings, New_Price
                        FROM dbo.Tea
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptTeaCollection.DataSource = dt;
                            rptTeaCollection.DataBind();
                            phNoTea.Visible = false;
                        }
                        else
                        {
                            rptTeaCollection.DataSource = null;
                            rptTeaCollection.DataBind();
                            phNoTea.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblStatus.Text = "Error loading tea collection: " + Server.HtmlEncode(ex.Message);
                phNoTea.Visible = true;
            }
        }

        protected string GetImageUrl(object imageObj)
        {
            if (imageObj == null || imageObj == DBNull.Value || string.IsNullOrWhiteSpace(imageObj.ToString()))
            {
                return ResolveUrl("~/images/T1.jpg");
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
            return newPrice > 0 && oldPrice > newPrice;
        }

        protected string GetDisplayPrice(object priceObj, object newPriceObj)
        {
            decimal effectivePrice = GetEffectiveDecimalPrice(priceObj, newPriceObj);
            return effectivePrice.ToString("0.00", CultureInfo.InvariantCulture);
        }

        protected string GetNumericPrice(object priceObj, object newPriceObj)
        {
            decimal effectivePrice = GetEffectiveDecimalPrice(priceObj, newPriceObj);
            return effectivePrice.ToString("0.00", CultureInfo.InvariantCulture);
        }

        protected string FormatAmount(object amountObj)
        {
            return ParseDecimal(amountObj).ToString("0.00", CultureInfo.InvariantCulture);
        }

        private decimal GetEffectiveDecimalPrice(object priceObj, object newPriceObj)
        {
            decimal newPrice = ParseDecimal(newPriceObj);
            if (newPrice > 0)
                return newPrice;

            return ParseDecimal(priceObj);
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