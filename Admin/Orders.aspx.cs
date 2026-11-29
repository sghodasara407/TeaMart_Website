using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web.UI;

namespace TeaMart.Admin
{
    public partial class Orders : System.Web.UI.Page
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
                LoadAllOrders();
            }
        }

        private void LoadAllOrders()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    const string query = @"
                        SELECT id, user_id, email, address, pincode, total_payment, status, products_name, quantity, price, created_at
                        FROM dbo.Orders
                        ORDER BY id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptOrders.DataSource = dt;
                            rptOrders.DataBind();
                            phEmpty.Visible = false;
                        }
                        else
                        {
                            rptOrders.DataSource = null;
                            rptOrders.DataBind();
                            phEmpty.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error loading orders: " + Server.HtmlEncode(ex.Message);
                lblError.Visible = true;
                phEmpty.Visible = true;
            }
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
                return "-";

            DateTime dt;
            if (DateTime.TryParse(dateObj.ToString(), out dt))
                return dt.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);

            return "-";
        }

        protected string GetStatusText(object statusObj)
        {
            if (statusObj == null || statusObj == DBNull.Value || string.IsNullOrWhiteSpace(statusObj.ToString()))
                return "Pending";

            return statusObj.ToString().Trim();
        }

        protected string GetStatusClass(object statusObj)
        {
            string status = GetStatusText(statusObj);
            return status.Equals("Completed", StringComparison.OrdinalIgnoreCase) ||
                   status.Equals("Delivered", StringComparison.OrdinalIgnoreCase)
                ? "status-completed"
                : "status-pending";
        }
    }
}