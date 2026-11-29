
using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Net;
using System.Net.Mail;
using System.Web.UI;

namespace TeaMart
{
    public partial class Contact : System.Web.UI.Page
    {
        private string GetConnectionString()
        {
            ConnectionStringSettings cs =
                ConfigurationManager.ConnectionStrings["TeaMartDB"];

            if (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            {
                return cs.ConnectionString;
            }

            return @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True;Connect Timeout=30";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSendMessage_Click(object sender, EventArgs e)
        {
            Page.Validate();

            if (!Page.IsValid)
                return;

            string firstName = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string yourMessage = txtMessage.Text.Trim();

            try
            {
                SaveMessageToDatabase(firstName, email, yourMessage);

                SendEmailToAdmin(firstName, email, yourMessage);

                txtName.Text = "";
                txtEmail.Text = "";
                txtMessage.Text = "";

                lblStatus.Text = "Thank you! Your message has been sent successfully.";
                lblStatus.CssClass = "status-msg status-success";
                lblStatus.Visible = true;
            }
            catch (Exception ex)
            {
                lblStatus.Text = "Error: " + Server.HtmlEncode(ex.Message);
                lblStatus.CssClass = "status-msg status-error";
                lblStatus.Visible = true;
            }
        }

        private void SaveMessageToDatabase(
            string firstName,
            string email,
            string yourMessage)
        {
            using (SqlConnection con = new SqlConnection(GetConnectionString()))
            {
                const string query = @"
                    INSERT INTO dbo.Contact
                    (First_Name, Email, Your_Message, Status)
                    VALUES
                    (@First_Name, @Email, @Your_Message, @Status)";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.Add("@First_Name", SqlDbType.NChar, 255).Value = firstName;

                    cmd.Parameters.Add("@Email", SqlDbType.NChar, 255).Value = email;

                    cmd.Parameters.Add("@Your_Message", SqlDbType.Text).Value = yourMessage;

                    cmd.Parameters.Add("@Status", SqlDbType.NChar, 10).Value = "Pending";

                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }
        }

        private void SendEmailToAdmin(
            string firstName,
            string email,
            string yourMessage)
        {
            // Replace these with your new Gmail credentials.
            string senderEmail = "sujalpatel8017@gmail.com";
            string appPassword = "ygzjiwbyxqhjneax";
            string adminEmail = "sujalpatel8017@gmail.com";

            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

            string safeName = Server.HtmlEncode(firstName);
            string safeEmail = Server.HtmlEncode(email);
            string safeMessage = Server.HtmlEncode(yourMessage);

            using (MailMessage mail = new MailMessage())
            {
                mail.From = new MailAddress(senderEmail, "TeaMart Contact");

                mail.To.Add(adminEmail);

                mail.ReplyToList.Add(new MailAddress(email, firstName));

                mail.Subject = "New Contact Message from " + firstName + " - TeaMart";

                mail.IsBodyHtml = true;

                mail.Body = $@"
                    <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e2e8f0; border-radius: 10px; overflow: hidden;'>

                        <div style='background-color: #143823; color: #ffffff; padding: 20px; text-align: center;'>
                            <h2 style='margin: 0; font-size: 20px;'>New Contact Inquiry - TeaMart</h2>
                        </div>

                        <div style='padding: 25px; background-color: #ffffff; color: #1e293b;'>
                            <p><strong>Full Name:</strong> {safeName}</p>

                            <p><strong>Email Address:</strong>
                                <a href='mailto:{safeEmail}'>{safeEmail}</a>
                            </p>

                            <p><strong>Message:</strong></p>

                            <div style='background-color: #f8fafc; border-left: 4px solid #10b981; padding: 14px; border-radius: 4px; white-space: pre-line;'>
                                {safeMessage}
                            </div>
                        </div>

                        <div style='background-color: #f1f5f9; padding: 12px; text-align: center; font-size: 12px; color: #64748b;'>
                            Stored in TeaMart Contact Database (Status: Pending)
                        </div>

                    </div>";

                using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
                {
                    smtp.EnableSsl = true;
                    smtp.UseDefaultCredentials = false;

                    smtp.Credentials = new NetworkCredential(
                        senderEmail,
                        appPassword.Replace(" ", "")
                    );

                    smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                    smtp.Timeout = 20000;

                    smtp.Send(mail);
                }
            }
        }
    }
}
