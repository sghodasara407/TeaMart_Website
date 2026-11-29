<%@ Page Title="Admin Profile" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>
<%@ Import Namespace="System.Data.SqlClient" %>
<%@ Import Namespace="System.IO" %>
<%@ Import Namespace="System.Drawing" %>

<script runat="server">
    string connStr = @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True";

    protected void Page_Load(object sender, EventArgs e)
    {
        // Jo admin login na hoy to Admin Login page par redirect karo
        if (Session["AdminId"] == null && Session["AdminEmail"] == null)
        {
            Response.Redirect("Login.aspx");
            return;
        }

        if (!IsPostBack)
        {
            LoadAdminProfile();
        }
    }

    private void LoadAdminProfile()
    {
        try
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();
                string query = "SELECT AdminId, Full_Name, Email, Profile_Picture FROM [AdminRegister] WHERE AdminId = @AdminId";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    cmd.Parameters.AddWithValue("@AdminId", Session["AdminId"].ToString());

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            string fullName = dr["Full_Name"].ToString().Trim();
                            string email = dr["Email"].ToString().Trim();
                            string picPath = dr["Profile_Picture"].ToString().Trim();

                            txtUsername.Text = fullName;
                            txtEmail.Text = email;
                            lblAdminDisplayName.Text = fullName;

                            if (!string.IsNullOrEmpty(picPath) && picPath != "default-admin.png")
                            {
                                imgAdminProfile.ImageUrl = picPath;
                            }
                            else
                            {
                                imgAdminProfile.ImageUrl = "~/images/Shreyu.png";
                            }
                        }
                    }
                }
            }
        }
        catch (Exception ex)
        {
            lblMessage.Visible = true;
            lblMessage.ForeColor = Color.Red;
            lblMessage.Text = "Error loading profile: " + ex.Message;
        }
    }

    protected void btnUpdateProfile_Click(object sender, EventArgs e)
    {
        if (Session["AdminId"] == null)
        {
            Response.Redirect("Login.aspx");
            return;
        }

        string newName = txtUsername.Text.Trim();
        string newEmail = txtEmail.Text.Trim();
        string newPass = txtPassword.Text.Trim();
        string confirmPass = txtConfirmPassword.Text.Trim();

        if (string.IsNullOrEmpty(newName) || string.IsNullOrEmpty(newEmail))
        {
            lblMessage.Visible = true;
            lblMessage.ForeColor = Color.Red;
            lblMessage.Text = "Username and Email are required!";
            return;
        }

        // Jo password field ma kaik lakhyu hoy to j validate karo
        if (!string.IsNullOrEmpty(newPass) || !string.IsNullOrEmpty(confirmPass))
        {
            if (newPass.Length < 6)
            {
                lblMessage.Visible = true;
                lblMessage.ForeColor = Color.Red;
                lblMessage.Text = "New password must be at least 6 characters!";
                return;
            }
            if (newPass != confirmPass)
            {
                lblMessage.Visible = true;
                lblMessage.ForeColor = Color.Red;
                lblMessage.Text = "New Password and Confirm Password do not match!";
                return;
            }
        }

        try
        {
            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                // Check karo ke navo email bijo koi admin use to nathi kartu ne
                string checkEmailQuery = "SELECT COUNT(*) FROM [AdminRegister] WHERE Email = @Email AND AdminId <> @AdminId";
                using (SqlCommand checkCmd = new SqlCommand(checkEmailQuery, con))
                {
                    checkCmd.Parameters.AddWithValue("@Email", newEmail);
                    checkCmd.Parameters.AddWithValue("@AdminId", Session["AdminId"].ToString());
                    int exists = (int)checkCmd.ExecuteScalar();

                    if (exists > 0)
                    {
                        lblMessage.Visible = true;
                        lblMessage.ForeColor = Color.Red;
                        lblMessage.Text = "This email is already registered with another admin!";
                        return;
                    }
                }

                // Profile Picture check & upload
                string imagePath = imgAdminProfile.ImageUrl;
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

                // Update query (jo password nakhyo hoy to password sathe, nahi to password vagar)
                string updateQuery;
                if (!string.IsNullOrEmpty(newPass))
                {
                    updateQuery = @"UPDATE [AdminRegister] 
                                    SET Full_Name = @Full_Name, 
                                        Email = @Email, 
                                        Password = @Password, 
                                        Profile_Picture = @Profile_Picture 
                                    WHERE AdminId = @AdminId";
                }
                else
                {
                    updateQuery = @"UPDATE [AdminRegister] 
                                    SET Full_Name = @Full_Name, 
                                        Email = @Email, 
                                        Profile_Picture = @Profile_Picture 
                                    WHERE AdminId = @AdminId";
                }

                using (SqlCommand cmd = new SqlCommand(updateQuery, con))
                {
                    cmd.Parameters.AddWithValue("@Full_Name", newName);
                    cmd.Parameters.AddWithValue("@Email", newEmail);
                    cmd.Parameters.AddWithValue("@Profile_Picture", imagePath);
                    cmd.Parameters.AddWithValue("@AdminId", Session["AdminId"].ToString());

                    if (!string.IsNullOrEmpty(newPass))
                    {
                        cmd.Parameters.AddWithValue("@Password", newPass);
                    }

                    int rows = cmd.ExecuteNonQuery();

                    if (rows > 0)
                    {
                        // Session ane UI update karo
                        Session["AdminName"] = newName;
                        Session["AdminEmail"] = newEmail;
                        Session["AdminPic"] = imagePath;

                        lblAdminDisplayName.Text = newName;
                        imgAdminProfile.ImageUrl = imagePath;
                        txtPassword.Text = "";
                        txtConfirmPassword.Text = "";

                        lblMessage.Visible = true;
                        lblMessage.ForeColor = Color.Green;
                        lblMessage.Text = "Admin profile updated successfully!";
                    }
                    else
                    {
                        lblMessage.Visible = true;
                        lblMessage.ForeColor = Color.Red;
                        lblMessage.Text = "Failed to update profile. Please try again.";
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
</script>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">

    <style>
        .admin-profile-page {
            width: 100%;
            min-height: 80vh;
            padding: 25px 15px;
            background: #f2f2f2;
            box-sizing: border-box;
        }

        .profile-wrapper {
            display: flex;
            justify-content: center;
            align-items: flex-start;
            width: 100%;
        }

        .profile-container {
            width: 430px;
            max-width: 100%;
            padding: 25px;
            background: #fff;
            border-radius: 15px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            box-sizing: border-box;
        }

        .profile-container h2 {
            margin: 0 0 20px;
            color: #333;
            text-align: center;
            font-size: 26px;
            font-weight: 600;
        }

        .profile-picture-wrapper {
            text-align: center;
            margin-bottom: 20px;
        }

        .profile-picture {
            width: 90px;
            height: 90px;
            display: block;
            margin: 0 auto 12px;
            object-fit: cover;
            border-radius: 50%;
            border: 3px solid #3B82F6;
            background: #f8f9fa;
        }

        .profile-name {
            font-size: 17px;
            font-weight: 600;
            color: #333;
            margin-bottom: 4px;
        }

        .profile-email {
            font-size: 13px;
            color: #6c757d;
            overflow-wrap: anywhere;
        }

        .field-label {
            display: block;
            margin-bottom: 6px;
            color: #333;
            font-size: 14px;
            font-weight: 600;
        }

        .profile-container .form-control {
            display: block;
            width: 100%;
            margin-bottom: 15px;
            padding: 10px 12px;
            border: 1px solid #ced4da;
            border-radius: 5px;
            background: #fff;
            box-sizing: border-box;
            font-size: 14px;
        }

        .profile-container .form-control:focus {
            border-color: #86b7fe;
            outline: 0;
            box-shadow: 0 0 0 0.2rem rgba(13, 110, 253, 0.20);
        }

        .profile-container .btn-update {
            display: block;
            width: 100%;
            padding: 11px;
            background: #0d6efd;
            border: 1px solid #0d6efd;
            border-radius: 5px;
            color: #fff;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .profile-container .btn-update:hover {
            background: #0b5ed7;
            border-color: #0a58ca;
        }

        .profile-container .btn-update:focus {
            outline: 0;
            box-shadow: 0 0 0 0.2rem rgba(49, 132, 253, 0.5);
        }

        .password-note {
            display: block;
            margin-top: -8px;
            margin-bottom: 15px;
            color: #6c757d;
            font-size: 12px;
        }

        @media (max-width: 576px) {
            .admin-profile-page {
                padding: 15px 10px;
            }

            .profile-container {
                padding: 20px;
            }
        }
    </style>

</asp:Content>


<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">

    <div class="admin-profile-page">

        <div class="profile-wrapper">

            <div class="profile-container">

                <h2>Admin Profile</h2>

                <asp:Label ID="lblMessage" runat="server" Visible="false"
                    Style="display:block; text-align:center; font-size:13.5px; font-weight:600; margin-bottom:14px;"></asp:Label>

                <div class="profile-picture-wrapper">

                    <asp:Image ID="imgAdminProfile" runat="server"
                        CssClass="profile-picture"
                        AlternateText="Admin Profile Picture"
                        ImageUrl="~/images/Shreyu.png" />

                    <div class="profile-name">
                        <asp:Label ID="lblAdminDisplayName" runat="server" Text="Administrator"></asp:Label>
                    </div>

                    <div class="profile-email">
                        Manage your account details
                    </div>

                </div>

                <div>
                    <label class="field-label">Username</label>

                    <asp:TextBox ID="txtUsername" runat="server"
                        CssClass="form-control"
                        placeholder="Enter username"
                        MaxLength="100" />
                </div>

                <div>
                    <label class="field-label">Email</label>

                    <asp:TextBox ID="txtEmail" runat="server"
                        CssClass="form-control"
                        TextMode="Email"
                        placeholder="Enter email address"
                        MaxLength="150" />
                </div>

                <div>
                    <label class="field-label">New Password</label>

                    <asp:TextBox ID="txtPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Leave blank to keep old password"
                        MaxLength="100" />

                    <span class="password-note">
                        Leave blank if you do not want to change your password.
                    </span>
                </div>

                <div>
                    <label class="field-label">Confirm Password</label>

                    <asp:TextBox ID="txtConfirmPassword" runat="server"
                        CssClass="form-control"
                        TextMode="Password"
                        placeholder="Confirm new password"
                        MaxLength="100" />
                </div>

                <div>
                    <label class="field-label">Profile Picture</label>

                    <asp:FileUpload ID="fuProfilePicture" runat="server"
                        CssClass="form-control" />
                </div>

                <asp:Button ID="btnUpdateProfile" runat="server"
                    Text="Update Admin Profile"
                    CssClass="btn-update"
                    CausesValidation="false"
                    OnClick="btnUpdateProfile_Click" />

            </div>

        </div>

    </div>

</asp:Content>