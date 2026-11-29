<%@ Page Language="C#" AutoEventWireup="true" %>

<script runat="server">
    protected void btnReset_Click(object sender, EventArgs e)
    {
        if (Page.IsValid)
        {
            lblMessage.Text = "A password reset link has been sent to your email.";
            lblMessage.CssClass = "success-message";
            lblMessage.Visible = true;
            pnlForm.Visible = false;
        }
    }
</script>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Forgot Password - Admin</title>

    <style>
        *, *::before, *::after {
            box-sizing: border-box;
        }

        html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            height: 100%;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            background-color: #d1d5db;
        }

        .forgot-wrapper {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            padding: 20px;
        }

        .forgot-card {
            width: 100%;
            max-width: 400px;
            background: #ffffff;
            border-radius: 12px;
            padding: 38px 34px 30px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.08);
        }

        .forgot-title {
            text-align: center;
            font-size: 20px;
            font-weight: 700;
            color: #111827;
            margin: 0 0 10px 0;
        }

        .forgot-description {
            text-align: center;
            font-size: 12px;
            color: #6b7280;
            margin: 0 0 24px 0;
            line-height: 1.5;
        }

        .form-group {
            margin-bottom: 16px;
        }

        .form-label {
            display: block;
            font-size: 11.5px;
            color: #4b5563;
            margin-bottom: 6px;
            font-weight: 500;
        }

        .form-control {
            width: 100%;
            height: 38px;
            padding: 8px 12px;
            border: 1px solid #e5e7eb;
            border-radius: 6px;
            font-size: 13px;
            color: #1f2937;
            background-color: #ffffff;
            outline: none;
            transition: border-color 0.15s ease-in-out;
        }

        .form-control:focus {
            border-color: #3b82f6;
        }

        .error-text {
            display: block;
            color: #ef4444;
            font-size: 11px;
            margin-top: 4px;
        }

        .btn-reset {
            display: block;
            width: 100%;
            height: 40px;
            background-color: #1a73e8;
            color: #ffffff;
            border: none;
            border-radius: 6px;
            font-size: 13.5px;
            font-weight: 600;
            cursor: pointer;
            margin-top: 10px;
            transition: background-color 0.2s ease;
        }

        .btn-reset:hover {
            background-color: #1557b0;
        }

        .footer-action-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 20px;
            font-size: 11.5px;
            color: #4b5563;
        }

        .footer-action-row a.login-link {
            color: #3b82f6;
            text-decoration: none;
            font-weight: 500;
        }

        .footer-action-row a.login-link:hover {
            text-decoration: underline;
        }

        .btn-back-home {
            display: inline-block;
            background-color: #1a73e8;
            color: #ffffff !important;
            font-size: 11.5px;
            font-weight: 500;
            padding: 7px 14px;
            border-radius: 5px;
            text-decoration: none;
            transition: background-color 0.2s ease;
        }

        .btn-back-home:hover {
            background-color: #1557b0;
        }

        .success-message {
            display: block;
            background-color: #def7ec;
            color: #03543f;
            font-size: 12.5px;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 16px;
            text-align: center;
            border: 1px solid #bcf0da;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="forgot-wrapper">
            <div class="forgot-card">
                <h2 class="forgot-title">Forgot Password</h2>
                <p class="forgot-description">
                    Enter your registered email address and we'll send you a link to reset your password.
                </p>

                <!-- Status Message -->
                <asp:Label ID="lblMessage" runat="server" Visible="false" />

                <asp:Panel ID="pnlForm" runat="server">
                    <!-- Email Input -->
                    <div class="form-group">
                        <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email Address:" />
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="admin@teamart.com" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email is required"
                            CssClass="error-text"
                            Display="Dynamic"
                            ValidationGroup="ForgotGroup" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                            ErrorMessage="Enter a valid email address"
                            CssClass="error-text"
                            Display="Dynamic"
                            ValidationGroup="ForgotGroup" />
                    </div>

                    <!-- Submit Button -->
                    <asp:Button ID="btnReset" runat="server"
                        Text="Send Reset Link"
                        CssClass="btn-reset"
                        ValidationGroup="ForgotGroup"
                        OnClick="btnReset_Click" />
                </asp:Panel>

                <!-- Bottom Footer Navigation -->
                <div class="footer-action-row">
                    
                    <a href="Login.aspx" class="btn-back-home">Back to Login</a>
                </div>
            </div>
        </div>
    </form>
</body>
</html>