<%@ Page Title="Reply to User" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.Net" %>
<%@ Import Namespace="System.Net.Mail" %>

<script runat="server">
    string connStr = ConfigurationManager.ConnectionStrings["TeaMartDB"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            if (Request.QueryString["id"] != null)
            {
                hfContactId.Value = Request.QueryString["id"];
                LoadContactMessage(hfContactId.Value);
            }
            else
            {
                Response.Redirect("~/Admin/Contacte.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }

    private void LoadContactMessage(string id)
    {
        try
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                string query = "SELECT Id, First_Name, Email, Your_Message, Replay, Status FROM dbo.Contact WHERE Id = @Id";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@Id", id);
                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            string userName = dr["First_Name"] != DBNull.Value ? dr["First_Name"].ToString().Trim() : "";
                            string userEmail = dr["Email"] != DBNull.Value ? dr["Email"].ToString().Trim() : "";
                            string userMsg = dr["Your_Message"] != DBNull.Value ? dr["Your_Message"].ToString() : "";
                            string existingReply = dr["Replay"] != DBNull.Value ? dr["Replay"].ToString() : "";

                            litTitleName.Text = userName;
                            lblName.Text = userName;
                            lblEmail.Text = userEmail;
                            lblMessage.Text = userMsg;
                            txtReply.Text = existingReply;
                        }
                        else
                        {
                            Response.Redirect("~/Admin/Contacte.aspx", false);
                            Context.ApplicationInstance.CompleteRequest();
                        }
                    }
                }
            }
        }
        catch (Exception ex)
        {
            lblAlert.Text = "Error loading message: " + ex.Message;
            lblAlert.CssClass = "form-alert alert-danger";
            lblAlert.Visible = true;
        }
    }

    protected void btnSendReply_Click(object sender, EventArgs e)
    {
        string replyText = txtReply.Text.Trim();
        string contactId = hfContactId.Value;
        string userName = lblName.Text.Trim();
        string userEmail = lblEmail.Text.Trim();
        string originalMsg = lblMessage.Text.Trim();

        if (string.IsNullOrEmpty(replyText))
        {
            lblAlert.Text = "Please write a reply message before sending.";
            lblAlert.CssClass = "form-alert alert-danger";
            lblAlert.Visible = true;
            return;
        }

        try
        {
            // 1. User na Email ID par Gmail thi Reply send karva mate
            SendReplyEmailToUser(userName, userEmail, originalMsg, replyText);

            // 2. Database (dbo.Contact) ma Replay ane Status = 'Replied' update karva mate
            using (SqlConnection con = new SqlConnection(connStr))
            {
                string query = "UPDATE dbo.Contact SET Replay = @Replay, Status = @Status WHERE Id = @Id";
                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@Replay", replyText);
                    cmd.Parameters.AddWithValue("@Status", "Replied");
                    cmd.Parameters.AddWithValue("@Id", contactId);

                    con.Open();
                    cmd.ExecuteNonQuery();
                }
            }

            lblAlert.Text = "Reply has been sent successfully to " + userEmail + "!";
            lblAlert.CssClass = "form-alert alert-success";
            lblAlert.Visible = true;
        }
        catch (Exception ex)
        {
            string realError = ex.InnerException != null ? ex.InnerException.Message : ex.Message;
            lblAlert.Text = "Failed to send reply: " + realError;
            lblAlert.CssClass = "form-alert alert-danger";
            lblAlert.Visible = true;
        }
    }

    private void SendReplyEmailToUser(string userName, string userEmail, string originalMsg, string replyText)
    {
        // Tamara sacha Gmail ID ane 16-digit Google App Password ahiya mukjo
        string senderEmail = "sujalpatel8017@gmail.com";
        string appPassword = "ygzj iwby xqhj neax";

        // Aa line SmtpClient banavta pehla j mukvi jaruri chhe
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12 | (SecurityProtocolType)3072;

        using (MailMessage mail = new MailMessage())
        {
            mail.From = new MailAddress(senderEmail, "TeaMart Support");
            mail.To.Add(userEmail);
            mail.Subject = "Reply to your inquiry - TeaMart Support";
            mail.IsBodyHtml = true;

            mail.Body = string.Format(@"
                <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e2e8f0; border-radius: 10px; overflow: hidden;'>
                    <div style='background-color: #143823; color: #ffffff; padding: 20px; text-align: center;'>
                        <h2 style='margin: 0; font-size: 20px;'>TeaMart Customer Support</h2>
                    </div>
                    <div style='padding: 25px; background-color: #ffffff; color: #1e293b;'>
                        <p style='margin: 0 0 14px 0;'>Hello <strong>{0}</strong>,</p>
                        <p style='margin: 0 0 14px 0;'>Thank you for contacting TeaMart. Here is our response to your message:</p>
                        
                        <div style='background-color: #ecfdf5; border-left: 4px solid #10b981; padding: 14px; border-radius: 4px; margin-bottom: 18px; white-space: pre-line;'>
                            {1}
                        </div>

                        <p style='margin: 0 0 6px 0; font-size: 12px; color: #64748b;'><strong>Your Original Message:</strong></p>
                        <div style='background-color: #f8fafc; border: 1px solid #e2e8f0; padding: 10px 12px; border-radius: 4px; font-size: 12.5px; color: #475569; white-space: pre-line;'>
                            {2}
                        </div>
                    </div>
                    <div style='background-color: #f1f5f9; padding: 12px; text-align: center; font-size: 12px; color: #64748b;'>
                        Warm Regards, Team TeaMart
                    </div>
                </div>", userName, replyText, originalMsg);

            using (SmtpClient smtp = new SmtpClient("smtp.gmail.com", 587))
            {
                smtp.EnableSsl = true;
                smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                smtp.UseDefaultCredentials = false;
                smtp.Credentials = new NetworkCredential(senderEmail, appPassword.Replace(" ", ""));
                smtp.Timeout = 20000;
                smtp.Send(mail);
            }
        }
    }
</script>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .reply-page-wrapper {
            padding: 20px;
            min-height: 80vh;
            background: #faf9f5;
            font-family: Arial, Helvetica, sans-serif;
        }

        .back-btn-wrapper {
            max-width: 580px;
            margin: 10px auto 20px auto;
        }

        .btn-back {
            display: inline-block;
            background-color: #1a73e8;
            color: #ffffff !important;
            padding: 8px 18px;
            border-radius: 6px;
            font-size: 13.5px;
            font-weight: 500;
            text-decoration: none !important;
            transition: background-color 0.2s ease;
        }

        .btn-back:hover {
            background-color: #1557b0;
        }

        .reply-card {
            max-width: 580px;
            margin: 0 auto;
            background: #ffffff;
            border-radius: 14px;
            padding: 32px 34px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.06);
            border: 1px solid #f1f0ea;
            box-sizing: border-box;
        }

        .reply-header {
            font-size: 22px;
            font-weight: 700;
            color: #1e2530;
            text-align: center;
            margin: 0 0 24px 0;
        }

        .contact-info-panel {
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 16px 18px;
            margin-bottom: 22px;
            font-size: 13px;
            line-height: 1.65;
            color: #334155;
        }

        .info-row {
            margin-bottom: 8px;
        }

        .info-row:last-child {
            margin-bottom: 0;
        }

        .info-label {
            font-weight: 700;
            color: #0f172a;
            display: inline-block;
            min-width: 70px;
        }

        .form-label-custom {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
            color: #333d4b;
            font-size: 12.5px;
        }

        .reply-textarea {
            width: 100%;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            padding: 11px 13px;
            font-size: 13.5px;
            color: #1e293b;
            resize: vertical;
            min-height: 120px;
            outline: none;
            box-sizing: border-box;
            background: #ffffff;
            transition: border-color 0.2s ease;
            font-family: inherit;
        }

        .reply-textarea:focus {
            border-color: #1a73e8;
            box-shadow: 0 0 0 3px rgba(26, 115, 232, 0.15);
        }

        .btn-send {
            display: block;
            width: 100%;
            padding: 11px;
            background-color: #1a73e8;
            color: #ffffff;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            margin-top: 16px;
            transition: background-color 0.2s ease;
        }

        .btn-send:hover {
            background-color: #1557b0;
        }

        .form-alert {
            display: block;
            margin-bottom: 16px;
            text-align: center;
            font-size: 13px;
            font-weight: 600;
            padding: 9px 12px;
            border-radius: 6px;
        }

        .alert-success {
            background-color: #def7ec;
            color: #03543f;
            border: 1px solid #bcf0da;
        }

        .alert-danger {
            background-color: #fef2f2;
            color: #dc2626;
            border: 1px solid #fee2e2;
        }

        html[data-bs-theme="dark"] .reply-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .reply-header,
        html[data-bs-theme="dark"] .form-label-custom,
        html[data-bs-theme="dark"] .info-label {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .contact-info-panel {
            background-color: #1e2124;
            border-color: #495057;
            color: #cbd5e1;
        }

        html[data-bs-theme="dark"] .reply-textarea {
            background-color: #1e2124;
            border-color: #495057;
            color: #f8fafc;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="reply-page-wrapper">
        
        <div class="back-btn-wrapper">
            <asp:HyperLink 
                ID="lnkBack" 
                runat="server" 
                NavigateUrl="~/Admin/Contacte.aspx" 
                CssClass="btn-back">
                &larr; Back to Contacts
            </asp:HyperLink>
        </div>

        <div class="reply-card">
            <asp:HiddenField ID="hfContactId" runat="server" />
            
            <h2 class="reply-header">
                Reply to <asp:Literal ID="litTitleName" runat="server"></asp:Literal>
            </h2>

            <div class="contact-info-panel">
                <div class="info-row">
                    <span class="info-label">Name:</span> 
                    <asp:Label ID="lblName" runat="server"></asp:Label>
                </div>
                <div class="info-row">
                    <span class="info-label">Email:</span> 
                    <asp:Label ID="lblEmail" runat="server"></asp:Label>
                </div>
                <div class="info-row">
                    <span class="info-label">Message:</span> 
                    <asp:Label ID="lblMessage" runat="server"></asp:Label>
                </div>
            </div>

            <asp:Label ID="lblAlert" runat="server" Visible="false"></asp:Label>

            <div>
                <label class="form-label-custom">Reply Message</label>
                <asp:TextBox 
                    ID="txtReply" 
                    runat="server" 
                    TextMode="MultiLine" 
                    Rows="5" 
                    CssClass="reply-textarea" 
                    placeholder="Type your reply here...">
                </asp:TextBox>
                
                <asp:Button 
                    ID="btnSendReply" 
                    runat="server" 
                    Text="Send Reply" 
                    CssClass="btn-send" 
                    CausesValidation="false" 
                    OnClick="btnSendReply_Click" />
            </div>
        </div>
    </div>
</asp:Content>