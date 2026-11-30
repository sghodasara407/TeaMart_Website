<%@ Page Title="Account Activation - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="ActivateAccount.aspx.cs" Inherits="TeaMart.FirstUser.ActivateAccount" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .activate-bg {
            background: linear-gradient(135deg, #51BDDC 0%, #3aa3c2 100%);
            min-height: 82vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 50px 20px;
        }

        .activate-wrapper {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 35px;
            width: 100%;
            max-width: 1050px;
        }

        .side-preview-img {
            width: 170px;
            height: 170px;
            border-radius: 20px;
            object-fit: cover;
            border: 5px solid #FFFFFF;
            box-shadow: 0 12px 28px rgba(0, 0, 0, 0.15);
            transition: transform 0.3s ease;
        }

        .side-preview-img:hover {
            transform: scale(1.05);
        }

        .activate-card {
            background-color: #FFFFFF;
            border-radius: 24px;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.18);
            width: 100%;
            max-width: 480px;
            padding: 45px 40px;
            text-align: center;
            border-top: 6px solid #1E4D2B;
        }

        .status-icon-circle {
            width: 76px;
            height: 76px;
            background-color: #E6F4EA;
            color: #1E4D2B;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 22px auto;
            font-size: 36px;
            font-weight: bold;
            box-shadow: 0 6px 16px rgba(30, 77, 43, 0.15);
        }

        .activate-title {
            font-size: 26px;
            font-weight: 800;
            color: #1E4D2B;
            margin-bottom: 14px;
            letter-spacing: -0.3px;
        }

        .status-message {
            display: block;
            font-size: 15.5px;
            line-height: 1.6;
            margin-bottom: 30px;
            font-weight: 500;
        }

        .btn-login-go {
            display: inline-block;
            width: 100%;
            background-color: #153E26;
            color: #FFFFFF !important;
            font-size: 15.5px;
            font-weight: 700;
            padding: 14px 28px;
            border-radius: 10px;
            text-decoration: none;
            box-shadow: 0 6px 18px rgba(21, 62, 38, 0.25);
            transition: all 0.25s ease;
        }

        .btn-login-go:hover {
            background-color: #0E2B1A;
            transform: translateY(-2px);
            box-shadow: 0 8px 22px rgba(21, 62, 38, 0.35);
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="activate-bg">
        <div class="activate-wrapper">

            <!-- Left Side Image -->
            <div class="d-none d-lg-block">
                <img src="/images/T1.jpg" class="side-preview-img" alt="Tea Leaves" />
            </div>

            <!-- Center Verification Card -->
            <div class="activate-card">
                <div class="status-icon-circle">
                    &#10003;
                </div>

                <h2 class="activate-title">Account Verification</h2>

                <asp:Label ID="lblStatus" runat="server" CssClass="status-message"></asp:Label>

                <a href="Login.aspx" class="btn-login-go">
                    Proceed to Login &rarr;
                </a>
            </div>

            <!-- Right Side Image -->
            <div class="d-none d-lg-block">
                <img src="/images/C1.jpg" class="side-preview-img" alt="Coffee Cup" />
            </div>

        </div>
    </div>
</asp:Content>