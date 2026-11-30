<%@ Page Title="Reset Password - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="ResetPassword.aspx.cs" Inherits="TeaMart.FirstUser.ResetPassword" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .reset-bg {
            background-color: #92B29F;
            min-height: 90vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 60px 20px;
        }

        .reset-card {
            background-color: #FFFFFF;
            border-radius: 22px;
            box-shadow: 0 18px 45px rgba(0, 0, 0, 0.12);
            width: 100%;
            max-width: 480px;
            padding: 50px 42px;
            text-align: center;
        }

        .reset-title {
            font-size: 26px;
            font-weight: 800;
            color: #1E4D2B;
            margin-bottom: 10px;
        }

        .reset-desc {
            font-size: 13.5px;
            color: #718096;
            margin-bottom: 25px;
        }

        .reset-field {
            text-align: left;
            margin-bottom: 20px;
        }

        .reset-field label {
            font-size: 13px;
            font-weight: 700;
            color: #2D3748;
            margin-bottom: 7px;
            display: block;
        }

        .reset-input {
            width: 100%;
            border: 1.5px solid #CBD5E0;
            border-radius: 8px;
            padding: 12px 15px;
            font-size: 14px;
            color: #2D3748;
            outline: none;
            box-sizing: border-box;
            transition: 0.2s;
        }

        .reset-input:focus {
            border-color: #1E4D2B;
        }

        .btn-update-dark {
            background-color: #153E26;
            color: #FFFFFF;
            font-size: 15px;
            font-weight: 700;
            padding: 13px 0;
            border-radius: 8px;
            width: 100%;
            border: none;
            cursor: pointer;
            margin-top: 10px;
            transition: 0.2s;
        }

        .btn-update-dark:hover {
            background-color: #0E2B1A;
        }

        .text-danger-sm {
            color: #dc3545;
            font-size: 0.8rem;
            display: block;
            margin-top: 4px;
            font-weight: 500;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="reset-bg">
        <div class="reset-card">

            <div class="reset-title">Create New Password</div>
            <div class="reset-desc">Please enter your new password below.</div>

            <asp:Label ID="lblMsg" runat="server" Visible="false" CssClass="d-block mb-3 fw-bold" Font-Size="14px"></asp:Label>

            <asp:Panel ID="pnlResetForm" runat="server">
                <div class="reset-field">
                    <label>New Password</label>
                    <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" CssClass="reset-input" placeholder="Enter new password" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvNewPass" runat="server"
                        ControlToValidate="txtNewPassword"
                        ErrorMessage="Enter new password"
                        CssClass="text-danger-sm"
                        Display="Dynamic"
                        ValidationGroup="ResetGroup" />
                </div>

                <div class="reset-field">
                    <label>Confirm Password</label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="reset-input" placeholder="Re-enter new password" MaxLength="100" />
                    <asp:RequiredFieldValidator ID="rfvConfPass" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Enter confirm password"
                        CssClass="text-danger-sm"
                        Display="Dynamic"
                        ValidationGroup="ResetGroup" />
                    <asp:CompareValidator ID="cvPass" runat="server"
                        ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtNewPassword"
                        Operator="Equal"
                        Type="String"
                        ErrorMessage="Passwords do not match"
                        CssClass="text-danger-sm"
                        Display="Dynamic"
                        ValidationGroup="ResetGroup" />
                </div>

                <asp:Button ID="btnUpdatePassword" runat="server"
                    Text="Update Password"
                    CssClass="btn-update-dark"
                    CausesValidation="true"
                    ValidationGroup="ResetGroup"
                    OnClick="btnUpdatePassword_Click" />
            </asp:Panel>

            <div class="mt-3">
                <a href="Login.aspx" style="font-size: 13px; color: #1E4D2B; font-weight: 600; text-decoration: none;">
                    &larr; Back to Login
                </a>
            </div>

        </div>
    </div>
</asp:Content>