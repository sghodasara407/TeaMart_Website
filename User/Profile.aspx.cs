using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Drawing;
using System.Text.RegularExpressions;
using System.Web.UI;

namespace TeaMart.User
{
    public partial class UserProfile : System.Web.UI.Page
    {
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
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                LoadProfileData(userId);
            }
        }

        private void LoadProfileData(int userId)
        {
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

                    const string query = @"
                        SELECT TOP 1 First_Name, Last_Name, Email, Phone_Number, Address, Pincode
                        FROM dbo.Register
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(query, con))
                    {
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;

                        using (SqlDataReader rdr = cmd.ExecuteReader())
                        {
                            if (rdr.Read())
                            {
                                txtFirstName.Text = rdr["First_Name"] != DBNull.Value ? rdr["First_Name"].ToString().Trim() : string.Empty;
                                txtLastName.Text = rdr["Last_Name"] != DBNull.Value ? rdr["Last_Name"].ToString().Trim() : string.Empty;
                                txtEmail.Text = rdr["Email"] != DBNull.Value ? rdr["Email"].ToString().Trim() : string.Empty;
                                txtPhone.Text = rdr["Phone_Number"] != DBNull.Value ? rdr["Phone_Number"].ToString().Trim() : string.Empty;
                                txtAddress.Text = rdr["Address"] != DBNull.Value ? rdr["Address"].ToString().Trim() : string.Empty;
                                txtPincode.Text = rdr["Pincode"] != DBNull.Value ? rdr["Pincode"].ToString().Trim() : string.Empty;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error loading profile: " + ex.Message, false);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            int userId = GetLoggedInUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/FirstUser/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            string firstName = txtFirstName.Text.Trim();
            string lastName = txtLastName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string address = txtAddress.Text.Trim();
            string pincode = txtPincode.Text.Trim();

            if (string.IsNullOrWhiteSpace(firstName) || string.IsNullOrWhiteSpace(lastName) ||
                string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(phone) ||
                string.IsNullOrWhiteSpace(address) || string.IsNullOrWhiteSpace(pincode))
            {
                ShowMessage("Please fill in all profile fields.", false);
                return;
            }

            if (!Regex.IsMatch(phone, @"^[0-9]{10}$"))
            {
                ShowMessage("Please enter a valid 10-digit phone number.", false);
                return;
            }

            if (!Regex.IsMatch(pincode, @"^[0-9]{6}$"))
            {
                ShowMessage("Please enter a valid 6-digit pincode.", false);
                return;
            }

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

                    const string dupSql = "SELECT COUNT(1) FROM dbo.Register WHERE Email = @Email AND Id <> @Id";
                    using (SqlCommand dupCmd = new SqlCommand(dupSql, con))
                    {
                        dupCmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                        dupCmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;

                        if (Convert.ToInt32(dupCmd.ExecuteScalar()) > 0)
                        {
                            ShowMessage("This email address is already used by another account.", false);
                            return;
                        }
                    }

                    const string updateSql = @"
                        UPDATE dbo.Register
                        SET First_Name = @FirstName,
                            Last_Name = @LastName,
                            Email = @Email,
                            Phone_Number = @Phone,
                            Address = @Address,
                            Pincode = @Pincode
                        WHERE Id = @Id";

                    using (SqlCommand cmd = new SqlCommand(updateSql, con))
                    {
                        cmd.Parameters.Add("@FirstName", SqlDbType.NVarChar, 255).Value = firstName;
                        cmd.Parameters.Add("@LastName", SqlDbType.NVarChar, 255).Value = lastName;
                        cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                        cmd.Parameters.Add("@Phone", SqlDbType.NVarChar, 255).Value = phone;
                        cmd.Parameters.Add("@Address", SqlDbType.NVarChar, -1).Value = address;
                        cmd.Parameters.Add("@Pincode", SqlDbType.NVarChar, 20).Value = pincode;
                        cmd.Parameters.Add("@Id", SqlDbType.Int).Value = userId;

                        cmd.ExecuteNonQuery();
                    }

                    if (Session["UserEmail"] != null) Session["UserEmail"] = email;
                    if (Session["Email"] != null) Session["Email"] = email;

                    ShowMessage("Profile updated successfully!", true);
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Error updating profile: " + ex.Message, false);
            }
        }

        private int GetLoggedInUserId()
        {
            if (Session["UserId"] != null)
            {
                int uid;
                if (int.TryParse(Session["UserId"].ToString(), out uid) && uid > 0)
                    return uid;
            }

            string email = null;
            if (Session["UserEmail"] != null) email = Session["UserEmail"].ToString().Trim();
            else if (Session["Email"] != null) email = Session["Email"].ToString().Trim();

            if (!string.IsNullOrEmpty(email))
            {
                try
                {
                    using (SqlConnection con = new SqlConnection(GetConnectionString()))
                    {
                        const string q = "SELECT TOP 1 Id FROM dbo.Register WHERE Email = @Email";
                        using (SqlCommand cmd = new SqlCommand(q, con))
                        {
                            cmd.Parameters.Add("@Email", SqlDbType.NVarChar, 255).Value = email;
                            con.Open();
                            object res = cmd.ExecuteScalar();
                            if (res != null && res != DBNull.Value)
                            {
                                int uid = Convert.ToInt32(res);
                                Session["UserId"] = uid;
                                return uid;
                            }
                        }
                    }
                }
                catch { }
            }

            return 0;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMsg.Text = Server.HtmlEncode(message);
            lblMsg.ForeColor = isSuccess ? Color.Green : Color.Red;
            lblMsg.Visible = true;
        }
    }
}