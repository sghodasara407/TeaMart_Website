using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class Login : System.Web.UI.Page
    {
        string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    using (SqlConnection con = new SqlConnection(connStr))
                    {
                        con.Open();
                        // Query ma Status column pan add karyu chhe
                        string query = "SELECT Id, First_Name, Last_Name, Email, Status FROM [Register] WHERE Email = @Email AND Password = @Password";

                        using (SqlCommand cmd = new SqlCommand(query, con))
                        {
                            cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                            cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());

                            using (SqlDataReader dr = cmd.ExecuteReader())
                            {
                                if (dr.Read())
                                {
                                    string status = dr["Status"].ToString().Trim();

                                    // Jo Status Active hoy to j Session banavine login thava devu
                                    if (status.Equals("Active", StringComparison.OrdinalIgnoreCase))
                                    {
                                        Session["UserId"] = dr["Id"].ToString();
                                        Session["UserName"] = dr["First_Name"].ToString().Trim() + " " + dr["Last_Name"].ToString().Trim();
                                        Session["UserEmail"] = dr["Email"].ToString().Trim();

                                        Response.Redirect("~/User/Home.aspx");
                                    }
                                    else
                                    {
                                        lblMsg.Visible = true;
                                        lblMsg.ForeColor = Color.Red;
                                        lblMsg.Text = "Your account is Inactive. Please check your email to activate your account.";
                                    }
                                }
                                else
                                {
                                    lblMsg.Visible = true;
                                    lblMsg.ForeColor = Color.Red;
                                    lblMsg.Text = "Invalid Email or Password! Please register first if you don't have an account.";
                                }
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