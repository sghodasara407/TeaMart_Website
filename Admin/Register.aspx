<%@ Page Language="C#" AutoEventWireup="true" %>
<script runat="server">
    protected void btnRegister_Click(object sender, EventArgs e)
    {
        if (Page.IsValid)
        {
            // રજીસ્ટ્રેશન પછી લોગિન પેજ પર રીડાયરેક્ટ થશે
            Response.Redirect("Login.aspx");
        }
    }
</script>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Admin Register</title>

    <style>
        *, *::before, *::after {
            box-sizing: border-box;
        }

        html, body {
            margin: 0;
            padding: 0;
            width: 100%;
            min-height: 100%;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
            background-color: #d1d5db; /* લોગિન પેજ જેવો જ આછો ગ્રે બેકગ્રાઉન્ડ */
        }

        .register-wrapper {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            padding: 30px 15px;
        }

        .register-card {
            width: 100%;
            max-width: 440px;
            background: #ffffff;
            border-radius: 12px;
            padding: 36px 32px 28px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.08);
        }

        .register-title {
            text-align: center;
            font-size: 20px;
            font-weight: 700;
            color: #111827;
            margin: 0 0 22px 0;
        }

        .form-group {
            margin-bottom: 14px;
        }

        .form-label {
            display: block;
            font-size: 11.5px;
            color: #4b5563;
            margin-bottom: 5px;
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

        .form-control-file {
            padding: 5px 8px;
            font-size: 12px;
        }

        .error-text {
            display: block;
            color: #ef4444;
            font-size: 11px;
            margin-top: 3px;
        }

        .btn-register {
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
            margin-top: 18px;
            transition: background-color 0.2s ease;
        }

        .btn-register:hover {
            background-color: #1557b0;
        }

        .footer-action-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 18px;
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
            color: #ffffff;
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

        .register-message {
            display: block;
            text-align: center;
            color: #ef4444;
            font-size: 12px;
            margin-bottom: 12px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server" enctype="multipart/form-data">
        <div class="register-wrapper">
            <div class="register-card">
                <h2 class="register-title">Admin Register</h2>

                <asp:Label ID="lblMessage" runat="server" CssClass="register-message" Visible="false" />

                <!-- Full Name -->
                <div class="form-group">
                    <asp:Label ID="lblName" runat="server" AssociatedControlID="txtName" CssClass="form-label" Text="Full Name:" />
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvName" runat="server"
                        ControlToValidate="txtName"
                        ErrorMessage="Full name is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                </div>

                <!-- Email Address -->
                <div class="form-group">
                    <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email Address:" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="150" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server"
                        ControlToValidate="txtEmail"
                        ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                        ErrorMessage="Enter a valid email address"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                </div>

                <!-- Secret Admin Key -->
                <div class="form-group">
                    <asp:Label ID="lblAdminKey" runat="server" AssociatedControlID="txtAdminKey" CssClass="form-label" Text="Secret Admin Key:" />
                    <asp:TextBox ID="txtAdminKey" runat="server" CssClass="form-control" TextMode="Password" MaxLength="200" />
                    <asp:RequiredFieldValidator ID="rfvAdminKey" runat="server"
                        ControlToValidate="txtAdminKey"
                        ErrorMessage="Secret Admin Key is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                </div>

                <!-- Password -->
                <div class="form-group">
                    <asp:Label ID="lblPassword" runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="Password:" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" MaxLength="128" />
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                    <asp:RegularExpressionValidator ID="revPassword" runat="server"
                        ControlToValidate="txtPassword"
                        ValidationExpression="^[\s\S]{6,128}$"
                        ErrorMessage="Password must be at least 6 characters"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                </div>

                <!-- Confirm Password -->
                <div class="form-group">
                    <asp:Label ID="lblConfirm" runat="server" AssociatedControlID="txtConfirmPassword" CssClass="form-label" Text="Confirm Password:" />
                    <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password" MaxLength="128" />
                    <asp:RequiredFieldValidator ID="rfvConfirm" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Confirm password is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                    <asp:CompareValidator ID="cvPassword" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtPassword"
                        Operator="Equal"
                        Type="String"
                        ErrorMessage="Passwords do not match"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="RegisterGroup" />
                </div>

                <!-- Profile Picture (Optional) -->
                <div class="form-group">
                    <asp:Label ID="lblPicture" runat="server" AssociatedControlID="fuProfilePicture" CssClass="form-label" Text="Profile Picture (Optional):" />
                    <asp:FileUpload ID="fuProfilePicture" runat="server" CssClass="form-control form-control-file" />
                </div>

                <!-- Register Button -->
                <asp:Button ID="btnRegister" runat="server"
                    Text="Register Admin"
                    CssClass="btn-register"
                    CausesValidation="true"
                    ValidationGroup="RegisterGroup"
                    OnClick="btnRegister_Click" />

                <!-- Bottom Row: Login & Back to Home Button -->
                <div class="footer-action-row">
                    <div>
                        Already registered? <a href="Login.aspx" class="login-link">Login</a>
                    </div>
                    
                </div>
            </div>
        </div>
    </form>
</body>
</html>