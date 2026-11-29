using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace TeaMart.Admin
{
    public partial class Contacte : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["TeaMartDB"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindContactsData();
            }
        }

        private void BindContactsData()
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                string query = "SELECT Id, First_Name, Email, Your_Message, Replay, Status FROM dbo.Contact ORDER BY Id DESC";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptContacts.DataSource = dt;
                            rptContacts.DataBind();
                            trNoContacts.Visible = false;
                        }
                        else
                        {
                            rptContacts.DataSource = null;
                            rptContacts.DataBind();
                            trNoContacts.Visible = true;
                        }
                    }
                }
            }
        }
    }
}