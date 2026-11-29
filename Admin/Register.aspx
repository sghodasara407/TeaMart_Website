<%@ Page Language="C#" AutoEventWireup="true" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Drawing" %>

<script runat="server">
    string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

    protected void btnRegister_Click(object sender, EventArgs e)
    {
        if (Page.IsValid)
        {
            try
            {
                using (SqlConnection con = new SqlConnection(connStr))
                {
                    con.Open();

                    // 1. Check karo ke Email pehle thi registered to nathi ne
                    string checkQuery = "SELECT COUNT(*) FROM [AdminRegister] WHERE Email = @Email";
                    using (SqlCommand checkCmd = new SqlCommand(checkQuery, con))
                    {
                        checkCmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                        int count = (int)checkCmd.ExecuteScalar();

                        if (count > 0)
                        {
                            lblMessage.Visible = true;
                            lblMessage.ForeColor = Color.Red;
                            lblMessage.Text = "This Admin Email is already registered! Please Login.";
                            return;
                        }
                    }

                    // 2. Profile Picture Upload (Optional)
                    string imagePath = "default-admin.png"; // Jo photo select na kare to default naam
                    if (fuProfilePicture.HasFile)
                    {
                        string ext = Path.GetExtension(fuProfilePicture.FileName).ToLower();
                        if (ext == ".jpg" || ext == ".jpeg" || ext == ".png" || ext == ".webp")
                        {
                            string folderPath = Server.MapPath("~/images/Admin/");
                            if (!Directory.Exists(folderPath))
                            {
                                Directory.CreateDirectory(folderPath);
                            }

                            string fileName = Guid.NewGuid().ToString() + ext;
                            fuProfilePicture.SaveAs(Path.Combine(folderPath, fileName));
                            imagePath = "~/images/Admin/" + fileName;
                        }
                        else
                        {
                            lblMessage.Visible = true;
                            lblMessage.ForeColor = Color.Red;
                            lblMessage.Text = "Only .jpg, .jpeg, .png, or .webp images are allowed!";
                            return;
                        }
                    }

                    // 3. Insert Admin Data into AdminRegister Table
                    string insertQuery = @"INSERT INTO [AdminRegister] 
                                           (Full_Name, Email, Password, Profile_Picture) 
                                           VALUES 
                                           (@Full_Name, @Email, @Password, @Profile_Picture)";

                    using (SqlCommand cmd = new SqlCommand(insertQuery, con))
                    {
                        cmd.Parameters.AddWithValue("@Full_Name", txtName.Text.Trim());
                        cmd.Parameters.AddWithValue("@Email", txtEmail.Text.Trim());
                        cmd.Parameters.AddWithValue("@Password", txtPassword.Text.Trim());
                        cmd.Parameters.AddWithValue("@Profile_Picture", imagePath);

                        int rows = cmd.ExecuteNonQuery();

                        if (rows > 0)
                        {
                            string script = "alert('Admin Registered Successfully! Please Login.'); window.location='Login.aspx';";
                            ClientScript.RegisterStartupScript(this.GetType(), "AdminSuccess", script, true);
                        }
                        else
                        {
                            lblMessage.Visible = true;
                            lblMessage.ForeColor = Color.Red;
                            lblMessage.Text = "Registration failed. Please try again.";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblMessage.Visible = true;
                lblMessage.ForeColor = Color.Red;
                lblMessage.Text = "Error: " + ex.Message;
            }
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
            background-color: #d1d5db;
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

        .register-message {
            display: block;
            text-align: center;
            color: #ef4444;
            font-size: 12px;
            margin-bottom: 12px;
            font-weight: 600;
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

                <!-- Bottom Row: Login Link -->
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