using System;
using System.Data.SqlClient;
using System.Drawing;

namespace TeaMart.FirstUser
{
    public partial class ActivateAccount : System.Web.UI.Page
    {
        string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string token = Request.QueryString["token"];

                if (!string.IsNullOrEmpty(token))
                {
                    ActivateUser(token);
                }
                else
                {
                    lblStatus.ForeColor = Color.Red;
                    lblStatus.Text = "Invalid activation link.";
                }
            }
        }

        private void ActivateUser(string token)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    con.Open();

                    // Token match thay to Status 'Active' karo ane Token khali kari dyo jethi link fari use na thay
                    string updateQuery = "UPDATE [Register] SET Status = 'Active', Token = NULL WHERE Token = @Token AND Status = 'Inactive'";
                    using (SqlCommand cmd = new SqlCommand(updateQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@Token", token);
                        int rows = cmd.ExecuteNonQuery();

                        if (rows > 0)
                        {
                            lblStatus.ForeColor = Color.Green;
                            lblStatus.Text = "Your account has been activated successfully! You can now login.";
                        }
                        else
                        {
                            lblStatus.ForeColor = Color.OrangeRed;
                            lblStatus.Text = "This activation link is invalid or your account is already active.";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblStatus.ForeColor = Color.Red;
                lblStatus.Text = "Error: " + ex.Message;
            }
        }
    }
}