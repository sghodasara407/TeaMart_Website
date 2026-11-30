using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class ResetPassword : System.Web.UI.Page
    {
        string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string token = Request.QueryString["token"];

                if (string.IsNullOrEmpty(token) || !IsTokenValid(token))
                {
                    pnlResetForm.Visible = false;
                    lblMsg.Visible = true;
                    lblMsg.ForeColor = Color.Red;
                    lblMsg.Text = "Invalid or expired password reset link!";
                }
            }
        }

        private bool IsTokenValid(string token)
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();
                string query = "SELECT COUNT(*) FROM [Register] WHERE Token = @Token";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@Token", token);
                    int count = (int)cmd.ExecuteScalar();
                    return count > 0;
                }
            }
        }

        protected void btnUpdatePassword_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                string token = Request.QueryString["token"];

                if (string.IsNullOrEmpty(token))
                {
                    lblMsg.Visible = true;
                    lblMsg.ForeColor = Color.Red;
                    lblMsg.Text = "Invalid request!";
                    return;
                }

                try
                {
                    using (SqlConnection con = new SqlConnection(connStr))
                    {
                        con.Open();

                        // Password ane Confirm_Password update karo ane Token clear karo
                        string updateQuery = @"UPDATE [Register] 
                                               SET Password = @Password, Confirm_Password = @Confirm_Password, Token = NULL 
                                               WHERE Token = @Token";

                        using (SqlCommand cmd = new SqlCommand(updateQuery, con))
                        {
                            cmd.Parameters.AddWithValue("@Password", txtNewPassword.Text.Trim());
                            cmd.Parameters.AddWithValue("@Confirm_Password", txtConfirmPassword.Text.Trim());
                            cmd.Parameters.AddWithValue("@Token", token);

                            int rows = cmd.ExecuteNonQuery();

                            if (rows > 0)
                            {
                                string script = "alert('Password updated successfully! Please login with your new password.'); window.location='Login.aspx';";
                                ClientScript.RegisterStartupScript(this.GetType(), "ResetSuccess", script, true);
                            }
                            else
                            {
                                lblMsg.Visible = true;
                                lblMsg.ForeColor = Color.Red;
                                lblMsg.Text = "Link expired or invalid. Please request a new reset link.";
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    lblMsg.Visible = true;
                    lblMsg.ForeColor = Color.Red;
                    lblMsg.Text = "Error: " + ex.Message;
                }
            }
        }
    }
}