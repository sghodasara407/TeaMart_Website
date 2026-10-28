<%@ Page Language="C#" AutoEventWireup="true" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Admin Login</title>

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
            background-color: #d1d5db; /* બીજી ઈમેજ મુજબ આછો ગ્રે બેકગ્રાઉન્ડ */
        }

        .login-wrapper {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            padding: 20px;
        }

        .login-card {
            width: 100%;
            max-width: 400px;
            background: #ffffff;
            border-radius: 12px;
            padding: 38px 34px 30px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.08);
        }

        .login-title {
            text-align: center;
            font-size: 20px;
            font-weight: 700;
            color: #111827;
            margin: 0 0 24px 0;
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

        .forgot-link {
            display: block;
            font-size: 11.5px;
            color: #3b82f6;
            text-decoration: none;
            margin: 12px 0 16px 0;
        }

        .forgot-link:hover {
            text-decoration: underline;
        }

        .btn-login {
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
            transition: background-color 0.2s ease;
        }

        .btn-login:hover {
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

        .footer-action-row a.signup-link {
            color: #3b82f6;
            text-decoration: none;
            font-weight: 500;
        }

        .footer-action-row a.signup-link:hover {
            text-decoration: underline;
        }

        /* જમણી બાજુનું Back to Home બટન */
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

        .login-message {
            display: block;
            text-align: center;
            color: #ef4444;
            font-size: 12px;
            margin-bottom: 12px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="login-wrapper">
            <div class="login-card">
                <h2 class="login-title">Admin Login</h2>

                <asp:Label ID="lblMessage" runat="server" CssClass="login-message" Visible="false" />

                <!-- Email Input -->
                <div class="form-group">
                    <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail" CssClass="form-label" Text="Email:" />
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                        ControlToValidate="txtEmail"
                        ErrorMessage="Email is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="LoginGroup" />
                </div>

                <!-- Password Input -->
                <div class="form-group">
                    <asp:Label ID="lblPassword" runat="server" AssociatedControlID="txtPassword" CssClass="form-label" Text="Password:" />
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator ID="rfvPassword" runat="server"
                        ControlToValidate="txtPassword"
                        ErrorMessage="Password is required"
                        CssClass="error-text"
                        Display="Dynamic"
                        ValidationGroup="LoginGroup" />
                </div>

                <!-- Forgot Password -->
                <a href="ForgotPassword.aspx" class="forgot-link">Forgot password?</a>

                <!-- Login Button -->
                <asp:Button ID="btnLogin" runat="server"
                    Text="Login"
                    CssClass="btn-login"
                    ValidationGroup="LoginGroup"
                    PostBackUrl="Dashboard.aspx" />

                <!-- Bottom Row: Sign Up & Back to Home Button -->
                <div class="footer-action-row">
                    <div>
                        If you are not registered, please <a href="Register.aspx" class="signup-link">Sign Up</a>
                    </div>
                  
                </div>
            </div>
        </div>
    </form>
</body>
</html>