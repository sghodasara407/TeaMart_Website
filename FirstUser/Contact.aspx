<%@ Page Title="Contact Us - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="Contact.aspx.cs" Inherits="TeaMart.Contact" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .contact-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .contact-container {
            max-width: 1140px;
            margin: 0 auto;
            padding: 0 20px;
        }

        .contact-header {
            text-align: center;
            margin-bottom: 50px;
        }

        .contact-header h1 {
            font-size: 34px;
            font-weight: 800;
            color: #174226;
            margin: 0 0 10px 0;
            letter-spacing: -0.3px;
        }

        .contact-header p {
            font-size: 13.5px;
            color: #64748b;
            margin: 0;
        }

        .contact-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 45px;
            align-items: stretch;
        }

        .contact-img-card {
            background-color: #ffffff;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
            border: 1px solid #f1f0ea;
            height: 100%;
            min-height: 480px;
            display: flex;
        }

        .contact-img-card img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        .contact-form-card {
            background-color: #ffffff;
            border-radius: 18px;
            padding: 38px 40px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
            border: 1px solid #f1f0ea;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .form-title {
            font-size: 22px;
            font-weight: 800;
            color: #174226;
            margin: 0 0 24px 0;
            letter-spacing: -0.2px;
        }

        .form-group {
            margin-bottom: 18px;
        }

        .field-label {
            display: block;
            font-size: 12px;
            font-weight: 600;
            color: #2d3748;
            margin-bottom: 6px;
        }

        .custom-input {
            width: 100%;
            box-sizing: border-box;
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            padding: 11px 16px;
            font-size: 13px;
            color: #1e293b;
            outline: none;
            transition: all 0.2s ease;
            font-family: inherit;
        }

        .custom-input:focus {
            background-color: #ffffff;
            border-color: #10b981;
            box-shadow: 0 0 0 3px rgba(16, 185, 129, 0.12);
        }

        .custom-input::placeholder {
            color: #94a3b8;
            font-size: 13px;
        }

        textarea.custom-input {
            resize: vertical;
            min-height: 120px;
        }

        .btn-send-message {
            background-color: #143823;
            color: #ffffff !important;
            font-size: 12.5px;
            font-weight: 700;
            padding: 12px 28px;
            border-radius: 8px;
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
            transition: background-color 0.2s ease, transform 0.1s ease;
            width: fit-content;
            margin-top: 6px;
            letter-spacing: 0.3px;
        }

        .btn-send-message:hover {
            background-color: #0d2617;
            transform: translateY(-1px);
        }

        .text-danger-sm {
            color: #ef4444;
            font-size: 11.5px;
            display: block;
            margin-top: 4px;
            font-weight: 500;
        }

        .status-msg {
            display: block;
            padding: 10px 14px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 18px;
        }

        .status-success {
            background-color: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }

        .status-error {
            background-color: #fef2f2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        @media (max-width: 900px) {
            .contact-grid {
                grid-template-columns: 1fr;
                gap: 35px;
            }

            .contact-img-card {
                min-height: 320px;
                height: 320px;
            }

            .contact-form-card {
                padding: 30px 24px;
            }

            .contact-header h1 {
                font-size: 28px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="contact-page-bg">
        <div class="contact-container">

            <div class="contact-header">
                <h1>Contact Us</h1>
                <p>Have any questions? We're here to help!</p>
            </div>

            <div class="contact-grid">

                <div class="contact-img-card">
                    <img src='<%= ResolveUrl("~/images/T3.jpg") %>'
                         alt="Contact Us TeaMart" />
                </div>

                <div class="contact-form-card">
                    <h2 class="form-title">Get in Touch</h2>

                    <asp:Label ID="lblStatus" runat="server" Visible="false"></asp:Label>

                    <div class="form-group">
                        <label class="field-label">Full Name</label>

                        <asp:TextBox ID="txtName" runat="server"
                            CssClass="custom-input"
                            placeholder="Jane Doe">
                        </asp:TextBox>

                        <asp:RequiredFieldValidator
                            ID="rfvName"
                            runat="server"
                            ControlToValidate="txtName"
                            ErrorMessage="Enter your full name"
                            CssClass="text-danger-sm"
                            Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div class="form-group">
                        <label class="field-label">Email Address</label>

                        <asp:TextBox ID="txtEmail" runat="server"
                            CssClass="custom-input"
                            TextMode="Email"
                            placeholder="jane@example.com">
                        </asp:TextBox>

                        <asp:RequiredFieldValidator
                            ID="rfvEmail"
                            runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Enter your email"
                            CssClass="text-danger-sm"
                            Display="Dynamic">
                        </asp:RequiredFieldValidator>

                        <asp:RegularExpressionValidator
                            ID="revEmail"
                            runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$"
                            ErrorMessage="Enter a valid email address"
                            CssClass="text-danger-sm"
                            Display="Dynamic">
                        </asp:RegularExpressionValidator>
                    </div>

                    <div class="form-group">
                        <label class="field-label">Your Message</label>

                        <asp:TextBox ID="txtMessage" runat="server"
                            TextMode="MultiLine"
                            Rows="4"
                            CssClass="custom-input"
                            placeholder="How can we assist you today?">
                        </asp:TextBox>

                        <asp:RequiredFieldValidator
                            ID="rfvMessage"
                            runat="server"
                            ControlToValidate="txtMessage"
                            ErrorMessage="Enter your message"
                            CssClass="text-danger-sm"
                            Display="Dynamic">
                        </asp:RequiredFieldValidator>
                    </div>

                    <div>
                        <asp:Button
                            ID="btnSendMessage"
                            runat="server"
                            Text="Send Message  ❯"
                            CssClass="btn-send-message"
                            CausesValidation="true"
                            OnClick="btnSendMessage_Click" />
                    </div>

                </div>
            </div>
        </div>
    </div>
</asp:Content>
