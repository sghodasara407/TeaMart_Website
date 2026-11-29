using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace TeaMart
{
    public partial class Offer : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["TeaMartDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadOffers();
            }
        }

        private void LoadOffers()
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                // Active offers (ValidTo null hoy athva aaje/pachhi ni date hoy) show karva mate
                string query = @"SELECT * FROM dbo.Offers 
                                 WHERE ValidTo IS NULL OR ValidTo >= CAST(GETDATE() AS DATE)
                                 ORDER BY Id DESC";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptUserOffers.DataSource = dt;
                            rptUserOffers.DataBind();
                            pnlNoOffers.Visible = false;
                        }
                        else
                        {
                            rptUserOffers.DataSource = null;
                            rptUserOffers.DataBind();
                            pnlNoOffers.Visible = true;
                        }
                    }
                }
            }
        }

        // FirstUser folder mathi proper page par redirect karva mate
        protected string GetRedirectLink(object redirectUrlObj)
        {
            if (redirectUrlObj == null || redirectUrlObj == DBNull.Value || string.IsNullOrWhiteSpace(redirectUrlObj.ToString()))
            {
                return ResolveUrl("~/FirstUser/Tea.aspx");
            }

            string url = redirectUrlObj.ToString().Trim();

            // Jo database ma ~/User/Tea.aspx save hoy to FirstUser mate ~/FirstUser/Tea.aspx banavi dese
            if (url.StartsWith("~/User/", StringComparison.OrdinalIgnoreCase))
            {
                url = "~/FirstUser/" + url.Substring(7);
            }

            return ResolveUrl(url);
        }
    }
}