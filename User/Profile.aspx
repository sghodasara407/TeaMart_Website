<%@ Page Title="Update Profile - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="TeaMart.User.UserProfile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .profile-page-bg {
            background-color: #EEF4F8;
            min-height: 90vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 50px 20px;
        }

        .profile-wrapper {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 30px;
            width: 100%;
            max-width: 950px;
        }

        .side-deco-img {
            width: 130px;
            height: 130px;
            border-radius: 16px;
            object-fit: cover;
            border: 4px solid #FFFFFF;
            box-shadow: 0 10px 25px rgba(0,0,0,0.08);
        }

        .profile-card {
            background-color: #FFFFFF;
            border-radius: 20px;
            box-shadow: 0 15px 40px rgba(0,0,0,0.08);
            width: 100%;
            max-width: 540px;
            padding: 40px;
        }

        .profile-title {
            font-size: 24px;
            font-weight: 800;
            color: #1E4D2B;
            text-align: center;
            margin-bottom: 20px;
        }

        .form-label-custom {
            font-size: 12px;
            font-weight: 700;
            color: #718096;
            margin-bottom: 5px;
            display: block;
        }

        .input-profile {
            width: 100%;
            border: 1.5px solid #CBD5E0;
            border-radius: 8px;
            padding: 10px 14px;
            font-size: 13px;
            color: #2D3748;
            outline: none;
            margin-bottom: 14px;
            box-sizing: border-box;
        }

            .input-profile:focus {
                border-color: #1E4D2B;
            }

        .btn-update-profile {
            background-color: #F5B01E;
            color: #1A202C;
            font-size: 14px;
            font-weight: 700;
            padding: 12px;
            border-radius: 8px;
            width: 100%;
            border: none;
            margin-top: 10px;
            cursor: pointer;
            transition: 0.2s;
        }

            .btn-update-profile:hover {
                background-color: #E29E10;
            }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="profile-page-bg">
        <div class="profile-wrapper">
            <img src="/images/T1.jpg" class="side-deco-img d-none d-md-block" alt="Tea" />
            
            <div class="profile-card">
                <div class="profile-title">Update Profile</div>

                <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="d-block mb-3 text-center fw-bold" Font-Size="13.5px"></asp:Label>

                <div class="row">
                    <div class="col-6">
                        <label class="form-label-custom">First Name</label>
                        <asp:TextBox ID="txtFirstName" runat="server" CssClass="input-profile" MaxLength="50" required="required" />
                    </div>
                    <div class="col-6">
                        <label class="form-label-custom">Last Name</label>
                        <asp:TextBox ID="txtLastName" runat="server" CssClass="input-profile" MaxLength="50" required="required" />
                    </div>
                </div>

                <label class="form-label-custom">Email Address</label>
                <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="input-profile" MaxLength="100" required="required" />

                <label class="form-label-custom">Phone Number</label>
                <asp:TextBox ID="txtPhone" runat="server" CssClass="input-profile" MaxLength="10" required="required" />

                <div class="row">
                    <div class="col-md-8">
                        <label class="form-label-custom">Delivery Address</label>
                        <asp:TextBox ID="txtAddress" runat="server" CssClass="input-profile" MaxLength="250" required="required" />
                    </div>
                    <div class="col-md-4">
                        <label class="form-label-custom">Pincode</label>
                        <asp:TextBox ID="txtPincode" runat="server" CssClass="input-profile" MaxLength="6" placeholder="e.g. 360001" required="required" />
                    </div>
                </div>

                <asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="btn-update-profile" OnClick="btnSave_Click" />
            </div>

            <img src="/images/C1.jpg" class="side-deco-img d-none d-md-block" alt="Matcha" />
        </div>
    </div>
</asp:Content>