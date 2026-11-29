using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace TeaMart.Admin
{
    public partial class Users : System.Web.UI.Page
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
                LoadRegisteredUsers();
            }
        }

        private void LoadRegisteredUsers()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string ensureColSql = @"
                        IF COL_LENGTH('dbo.Register', 'Pincode') IS NULL
                        BEGIN
                            ALTER TABLE dbo.Register ADD Pincode NVARCHAR(20) NULL;
                        END";
                    using (SqlCommand colCmd = new SqlCommand(ensureColSql, con))
                    {
                        colCmd.ExecuteNonQuery();
                    }

                    const string query = @"
                        SELECT Id, First_Name, Last_Name, Email, Password, Phone_Number, Pincode, Address, Status, Token
                        FROM dbo.Register
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptUsers.DataSource = dt;
                            rptUsers.DataBind();
                            phEmpty.Visible = false;
                        }
                        else
                        {
                            rptUsers.DataSource = null;
                            rptUsers.DataBind();
                            phEmpty.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error loading registered users: " + Server.HtmlEncode(ex.Message);
                lblError.Visible = true;
                phEmpty.Visible = true;
            }
        }

        protected string GetStatusText(object statusObj)
        {
            if (statusObj == null || statusObj == DBNull.Value || string.IsNullOrWhiteSpace(statusObj.ToString()))
                return "Inactive";

            return statusObj.ToString().Trim();
        }

        protected string GetStatusClass(object statusObj)
        {
            string status = GetStatusText(statusObj);
            return status.Equals("Active", StringComparison.OrdinalIgnoreCase)
                ? "badge-status badge-active"
                : "badge-status badge-inactive";
        }
    }
}