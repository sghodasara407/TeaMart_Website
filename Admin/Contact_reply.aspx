<%@ Page Title="Reply to User" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<script runat="server">
    protected void btnSendReply_Click(object sender, EventArgs e)
    {
        string replyText = txtReply.Text.Trim();
        if (string.IsNullOrEmpty(replyText))
        {
            lblAlert.Text = "Please write a reply message before sending.";
            lblAlert.CssClass = "form-alert alert-danger";
            lblAlert.Visible = true;
            return;
        }

        // ઈમેલ મોકલવાનું લોજિક અહીં મૂકી શકો છો
        lblAlert.Text = "Reply has been sent successfully to " + lblEmail.Text + "!";
        lblAlert.CssClass = "form-alert alert-success";
        lblAlert.Visible = true;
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

        /* User Message Info Box */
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

        /* Input Form Elements */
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

        /* Alert Notifications */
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

        /* Dark Theme Support */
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
        
        <!-- Back Link -->
        <div class="back-btn-wrapper">
            <asp:HyperLink 
                ID="lnkBack" 
                runat="server" 
                NavigateUrl="~/Admin/Contacte.aspx" 
                CssClass="btn-back">
                &larr; Back to Contacts
            </asp:HyperLink>
        </div>

        <!-- Main Reply Card -->
        <div class="reply-card">
            
            <h2 class="reply-header">
                Reply to <asp:Literal ID="litTitleName" runat="server" Text="Rahul Sharma"></asp:Literal>
            </h2>

            <!-- Message Context Details Box -->
            <div class="contact-info-panel">
                <div class="info-row">
                    <span class="info-label">Name:</span> 
                    <asp:Label ID="lblName" runat="server" Text="Rahul Sharma"></asp:Label>
                </div>
                <div class="info-row">
                    <span class="info-label">Email:</span> 
                    <asp:Label ID="lblEmail" runat="server" Text="rahul@example.com"></asp:Label>
                </div>
                <div class="info-row">
                    <span class="info-label">Message:</span> 
                    <asp:Label ID="lblMessage" runat="server" Text="I would like to know more about wholesale tea prices and delivery times."></asp:Label>
                </div>
            </div>

            <!-- Status Alert Message -->
            <asp:Label ID="lblAlert" runat="server" Visible="false"></asp:Label>

            <!-- Reply Form Control -->
            <div>
                <label class="form-label-custom">Reply Message</label>
                <asp:TextBox 
                    ID="txtReply" 
                    runat="server" 
                    TextMode="MultiLine" 
                    Rows="5" 
                    CssClass="reply-textarea" 
                    placeholder="Type your reply here..." 
                    Text="Hello Rahul, thank you for reaching out. Here are the details regarding wholesale pricing...">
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