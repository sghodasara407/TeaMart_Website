using System;
using System.Data.SqlClient;
using System.Drawing;
using System.Net;
using System.Net.Mail;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class ForgotPassword : System.Web.UI.Page
    {
        string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            if (Page.IsValid)
            {
                try
                {
                    using (SqlConnection con = new SqlConnection(connStr))
                    {
                        con.Open();

                        // 1. Check if Email exists in Register table
                        string checkQuery = "SELECT First_Name FROM [Register] WHERE Email = @Email";
                        string firstName = "";

                        using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                        {
                            checkCmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                            object result = checkCmd.ExecuteScalar();

                            if (result == null)
                            {
                                lblMsg.Visible = true;
                                lblMsg.ForeColor = Color.Red;
                                lblMsg.Text = "This email address is not registered with us!";
                                return;
                            }
                            firstName = result.ToString().Trim();
                        }

                        // 2. Generate Reset Token & Save in Database
                        string resetToken = Guid.NewGuid().ToString();
                        string updateTokenQuery = "UPDATE [Register] SET Token = @Token WHERE Email = @Email";

                        using (SqlCommand updateCmd = new SqlCommand(updateTokenQuery, con))
                        {
                            updateCmd.Parameters.AddWithValue("@Token", resetToken);
                            updateCmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                            updateCmd.ExecuteNonQuery();
                        }

                        // 3. Send Reset Password Email
                        SendResetEmail(txtEmail.Text.Trim(), firstName, resetToken);

                        lblMsg.Visible = true;
                        lblMsg.ForeColor = Color.Green;
                        lblMsg.Text = "Password reset link has been sent to your email! Please check your inbox.";
                        txtEmail.Text = "";
                    }
                }
                catch (Exception ex)
                {
                    lblMsg.Visible = true;
                    lblMsg.ForeColor = Color.Red;
                    lblMsg.Text = "Error: " + (ex.InnerException != null ? ex.InnerException.Message : ex.Message);
                }
            }
        }

        private void SendResetEmail(string userEmail, string firstName, string token)
        {
            // TLS 1.2 ane TLS 1.3 banne enable karo jethi connection close na thay
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12 | SecurityProtocolType.Tls13;

            string baseUrl = Request.Url.GetLeftPart(UriPartial.Authority) + ResolveUrl("~/FirstUser/ResetPassword.aspx");
            string resetLink = $"{baseUrl}?token={token}";

            string fromEmail = "sujalpatel8017@gmail.com";
            string appPassword = "ygzj iwby xqhj neax"; // Ahiya tamaro 16-akshar no App Password nakho (space vagar)

            using (MailMessage mail = new MailMessage())
            {
                mail.From = new MailAddress(fromEmail, "TeaMart Support");
                mail.To.Add(userEmail);
                mail.Subject = "Reset Your TeaMart Password";
                mail.IsBodyHtml = true;

                mail.Body = $@"
            <div style='font-family: Arial, sans-serif; padding: 25px; border: 1px solid #e2e8f0; border-radius: 12px; max-width: 500px;'>
                <h2 style='color: #1E4D2B;'>Hello {firstName},</h2>
                <p style='color: #4A5568; font-size: 15px;'>We received a request to reset your TeaMart account password. Click the button below to set a new password:</p>
                <div style='margin: 25px 0;'>
                    <a href='{resetLink}' style='background-color: #153E26; color: #ffffff; padding: 12px 26px; text-decoration: none; border-radius: 8px; font-weight: bold; display: inline-block;'>
                        Reset Password
                    </a>
                </div>
                <p style='color: #718096; font-size: 12px;'>If you didn't request this, you can safely ignore this email.<br/>Link: {resetLink}</p>
            </div>";

                using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                {
                    smtp.EnableSsl = true;
                    smtp.UseDefaultCredentials = false;
                    smtp.Credentials = new NetworkCredential(fromEmail, appPassword);
                    smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                    smtp.Timeout = 30000;
                    smtp.Send(mail);
                }
            }
        }
    }
}