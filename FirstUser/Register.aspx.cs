using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Mail;
using System.Text;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class Register : System.Web.UI.Page
    {
        private const string SenderEmail = "sujalpatel8017@gmail.com";
        private const string SenderAppPassword = "ygzjiwbyxqhjneax";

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
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string firstName = txtFirstName.Text.Trim();
            string lastName = txtLastName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text.Trim();
            string confirmPassword = txtConfirmPassword.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string address = txtAddress.Text.Trim();
            string pincode = txtPincode.Text.Trim();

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

                    const string checkEmailSql = "SELECT COUNT(1) FROM dbo.Register WHERE Email = @Email";
                    using (SqlCommand chkCmd = new SqlCommand(checkEmailSql, con))
                    {
                        chkCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                        int count = Convert.ToInt32(chkCmd.ExecuteScalar());
                        if (count > 0)
                        {
                            ShowMessage("This email is already registered. Please login.", false);
                            return;
                        }
                    }

                    string token = Guid.NewGuid().ToString("N");

                    const string insertSql = @"
                        INSERT INTO dbo.Register
                            (First_Name, Last_Name, Email, Password, Confirm_Password, Phone_Number, Address, Pincode, Status, Token)
                        VALUES
                            (@FirstName, @LastName, @Email, @Password, @ConfirmPassword, @Phone, @Address, @Pincode, @Status, @Token)";

                    using (SqlCommand cmd = new SqlCommand(insertSql, con))
                    {
                        cmd.Parameters.Add("@FirstName", SqlDbType.NVarChar, 255).Value = firstName;
                        cmd.Parameters.Add("@LastName", SqlDbType.NVarChar, 255).Value = lastName;
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                        cmd.Parameters.Add("@Password", SqlDbType.NVarChar, 255).Value = password;
                        cmd.Parameters.Add("@ConfirmPassword", SqlDbType.NVarChar, 255).Value = confirmPassword;
                        cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 255).Value = phone;
                        cmd.Parameters.Add("@Address", SqlDbType.NVarChar, -1).Value = address;
                        cmd.Parameters.Add("@Pincode", SqlDbType.NVarChar, 20).Value = pincode;
                        cmd.Parameters.Add("@Status", SqlDbType.NVarChar, 255).Value = "Inactive";
                        cmd.Parameters.Add("@Token", SqlDbType.NVarChar, 255).Value = token;

                        cmd.ExecuteNonQuery();
                    }

                    string mailError;
                    bool mailSent = SendActivationEmail(email, firstName, token, out mailError);

                    ClearFields();

                    if (mailSent)
                    {
                        ShowMessage("Registration successful! Please check your email to activate your account. Redirecting to Login...", true);

                        string loginUrl = ResolveUrl("~/FirstUser/Login.aspx");
                        string redirectScript = "setTimeout(function() { window.location.href = '" + loginUrl + "'; }, 2500);";
                        ScriptManager.RegisterStartupScript(this, GetType(), "RedirectToLogin", redirectScript, true);
                    }
                    else
                    {
                        ShowMessage("Account created (Status: Inactive), but activation email failed: " + mailError, false);
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error: " + ex.Message, false);
            }
        }

        private bool SendActivationEmail(string toEmail, string firstName, string token, out string errorMessage)
        {
            errorMessage = string.Empty;

            if (string.IsNullOrWhiteSpace(SenderAppPassword) || SenderAppPassword == "YOUR_16_DIGIT_APP_PASSWORD")
            {
                errorMessage = "SenderAppPassword set nahi hai. Register.aspx.cs me 16-digit Gmail App Password dalein.";
                return false;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string baseUrl = Request.Url.GetLeftPart(UriPartial.Authority) + ResolveUrl("~/FirstUser/ActivateAccount.aspx");
                string activationLink = baseUrl + "?token=" + Uri.EscapeDataString(token);

                StringBuilder body = new StringBuilder();
                body.AppendLine("<div style='font-family:Arial,sans-serif;max-width:520px;margin:auto;border:1px solid #e2e8f0;border-radius:10px;padding:24px;'>");
                body.AppendLine("<h2 style='color:#174226;margin-top:0;'>Welcome to TeaMart, " + Server.HtmlEncode(firstName) + "!</h2>");
                body.AppendLine("<p>Click the button below to verify your email and activate your account:</p>");
                body.AppendLine("<p style='margin:22px 0;'><a href='" + activationLink + "' style='background:#153E26;color:#ffffff;padding:12px 24px;text-decoration:none;border-radius:6px;font-weight:bold;'>Activate Account</a></p>");
                body.AppendLine("<p style='font-size:12px;color:#64748b;'>If the button does not work, copy this link:<br/>" + activationLink + "</p>");
                body.AppendLine("</div>");

                using (MailMessage mail = new MailMessage())
                {
                    mail.From = new MailAddress(SenderEmail, "TeaMart");
                    mail.To.Add(toEmail);
                    mail.Subject = "Activate Your TeaMart Account";
                    mail.Body = body.ToString();
                    mail.IsBodyHtml = true;

                    using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                    {
                        smtp.EnableSsl = true;
                        smtp.UseDefaultCredentials = false;
                        smtp.Credentials = new NetworkCredential(SenderEmail, SenderAppPassword.Replace(" ", ""));
                        smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                        smtp.Timeout = 20000;
                        smtp.Send(mail);
                    }
                }

                return true;
            }
            catch (Exception ex)
            {
                errorMessage = ex.Message;
                return false;
            }
        }

        private void ClearFields()
        {
            txtFirstName.Text = string.Empty;
            txtLastName.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPassword.Text = string.Empty;
            txtConfirmPassword.Text = string.Empty;
            txtPhone.Text = string.Empty;
            txtAddress.Text = string.Empty;
            txtPincode.Text = string.Empty;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.ForeColor = isSuccess ? System.Drawing.Color.Green : System.Drawing.Color.Red;
            lblMsg.Visible = true;
        }
    }
}