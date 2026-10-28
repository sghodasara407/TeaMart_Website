<%@ Page Title="About Us - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs" Inherits="TeaMart.About" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />

    <style>
        .about-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .about-main-container {
            max-width: 1140px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Top Header */
        .about-header {
            text-align: center;
            margin-bottom: 55px;
        }

        .about-header h1 {
            font-size: 34px;
            font-weight: 800;
            color: #174226;
            margin: 0 0 10px 0;
            letter-spacing: -0.3px;
        }

        .about-header p {
            font-size: 13px;
            color: #64748b;
            max-width: 680px;
            margin: 0 auto;
            line-height: 1.6;
        }

        /* 2-Column Grid Layout */
        .about-grid {
            display: grid;
            grid-template-columns: 1.05fr 1fr;
            gap: 50px;
            align-items: center;
        }

        /* Left Image Card */
        .about-card-image {
            background-color: #ffffff;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid #f1f0ea;
        }

        .about-card-image img {
            width: 100%;
            height: auto;
            max-height: 440px;
            object-fit: cover;
            display: block;
        }

        /* Right Content Area */
        .about-details {
            padding-left: 10px;
        }

        .about-details h2 {
            font-size: 20px;
            font-weight: 800;
            color: #174226;
            margin: 0 0 12px 0;
            letter-spacing: -0.2px;
        }

        .about-details p {
            font-size: 12.5px;
            color: #64748b;
            line-height: 1.7;
            margin: 0 0 32px 0;
        }

        /* Checkmark Features List */
        .features-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .features-list li {
            font-size: 13px;
            font-weight: 600;
            color: #2d3748;
            margin-bottom: 14px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .features-list li i {
            color: #10b981;
            font-size: 15px;
        }

        /* Responsive Layout */
        @media (max-width: 900px) {
            .about-grid {
                grid-template-columns: 1fr;
                gap: 35px;
            }

            .about-details {
                padding-left: 0;
            }

            .about-header h1 {
                font-size: 28px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="about-page-bg">
        <div class="about-main-container">

            <!-- 1. Centered Header -->
            <div class="about-header">
                <h1>Welcome to TeaMart</h1>
                <p>Your one-stop shop for premium organic tea and ethically sourced coffee, delivered directly from sustainable farms to your cup.</p>
            </div>

            <!-- 2. Image and Content Section -->
            <div class="about-grid">

                <!-- Left: Steaming Tea Cup & Cookies Image -->
                <div class="about-card-image">
                    <img src='<%= ResolveUrl("~/images/T1.jpg") %>' 
                         alt="Tea and Cookies" 
                         onerror="this.src='/images/T1.jpg';" />
                </div>

                <!-- Right: Text & Checkpoints -->
                <div class="about-details">

                    <!-- Our Mission -->
                    <h2>Our Mission</h2>
                    <p>
                        At TeaMart, we are dedicated to providing you with the freshest, highest-quality, and most ethically sourced organic tea and coffee. Our mission is to promote mindful living and sustainable farming practices by making premium, artisanal brews easily accessible to everyone.
                    </p>

                    <!-- Why Choose Us -->
                    <h2>Why Choose Us?</h2>
                    <ul class="features-list">
                        <li>
                            <i class="fa-solid fa-circle-check"></i>
                            Premium Quality &amp; Organic Certified
                        </li>
                        <li>
                            <i class="fa-solid fa-circle-check"></i>
                            Direct Sourcing from Sustainable Farms
                        </li>
                        <li>
                            <i class="fa-solid fa-circle-check"></i>
                            Artisanal Roasting &amp; Blending
                        </li>
                        <li>
                            <i class="fa-solid fa-circle-check"></i>
                            Eco-Friendly Packaging
                        </li>
                    </ul>

                </div>

            </div>

        </div>
    </div>
</asp:Content>