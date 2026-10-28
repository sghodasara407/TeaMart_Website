<%@ Page Title="Exclusive Offers - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="Offer.aspx.cs" Inherits="TeaMart.Offer" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .offer-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .offers-container {
            max-width: 1260px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Top Large Orange Hero Banner */
        .exclusive-hero-banner {
            background-color: #f26544;
            color: #ffffff;
            border-radius: 18px;
            padding: 60px 25px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(242, 101, 68, 0.22);
            margin-bottom: 45px;
        }

        .exclusive-hero-banner h1 {
            font-size: 38px;
            font-weight: 900;
            letter-spacing: 1.5px;
            margin: 0 0 12px 0;
            text-transform: uppercase;
        }

        .exclusive-hero-banner p {
            font-size: 13.5px;
            color: #ffeae5;
            margin: 0;
            font-weight: 400;
        }

        /* 4 Cards Grid Layout */
        .figma-cards-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 22px;
        }

        /* Dark Navy Cards */
        .dark-offer-card {
            background-color: #1f2732;
            border-radius: 14px;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.12);
            transition: transform 0.25s ease, box-shadow 0.25s ease;
        }

        .dark-offer-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 28px rgba(0, 0, 0, 0.22);
        }

        /* Top Thumbnail Area */
        .offer-card-thumb {
            position: relative;
            height: 195px;
            width: 100%;
            background-color: #2c3644;
            overflow: hidden;
        }

        .offer-card-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        /* Badges */
        .badge-circle-green {
            position: absolute;
            top: 12px;
            right: 12px;
            background-color: #27ae60;
            color: #ffffff;
            width: 44px;
            height: 44px;
            border-radius: 50%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            font-size: 8.5px;
            font-weight: 800;
            line-height: 1.1;
            text-align: center;
            box-shadow: 0 3px 8px rgba(0, 0, 0, 0.25);
        }

        .badge-tag-yellow {
            position: absolute;
            top: 12px;
            right: 12px;
            background-color: #f5b01e;
            color: #1f2732;
            font-size: 10.5px;
            font-weight: 800;
            padding: 3px 8px;
            border-radius: 4px;
            text-transform: uppercase;
        }

        .badge-strip-red {
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            background-color: #d93829;
            color: #ffffff;
            font-size: 10px;
            font-weight: 800;
            text-align: center;
            padding: 5px 0;
            letter-spacing: 0.8px;
            text-transform: uppercase;
        }

        /* Card Content */
        .dark-card-body {
            padding: 22px 18px 24px 18px;
            text-align: center;
            display: flex;
            flex-direction: column;
            flex-grow: 1;
        }

        .offer-headline {
            font-size: 12.5px;
            font-weight: 800;
            color: #ffffff;
            letter-spacing: 0.5px;
            line-height: 1.45;
            min-height: 38px;
            margin: 0 0 12px 0;
            text-transform: uppercase;
        }

        .offer-subtext {
            font-size: 11px;
            color: #8fa0ad;
            line-height: 1.55;
            min-height: 44px;
            margin: 0 0 22px 0;
        }

        /* Green Button */
        .btn-shop-green {
            background-color: #27ae60;
            color: #ffffff !important;
            font-size: 12px;
            font-weight: 800;
            padding: 10px 0;
            border-radius: 7px;
            text-decoration: none;
            display: block;
            width: 100%;
            margin-top: auto;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: none;
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .btn-shop-green:hover {
            background-color: #219653;
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .figma-cards-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 600px) {
            .figma-cards-grid {
                grid-template-columns: 1fr;
            }
            .exclusive-hero-banner {
                padding: 40px 18px;
            }
            .exclusive-hero-banner h1 {
                font-size: 28px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="offer-page-bg">
        <div class="offers-container">

            <!-- Hero Banner -->
            <div class="exclusive-hero-banner">
                <h1>Exclusive Offers</h1>
                <p>Grab amazing deals on your favorite products before they're gone!</p>
            </div>

            <!-- 4 Dark Cards Grid -->
            <div class="figma-cards-grid">

                <!-- Card 1: 20% OFF ON PREMIUM TEAS -->
                <div class="dark-offer-card">
                    <div class="offer-card-thumb">
                        <img src='<%= ResolveUrl("~/images/C2.jpg") %>' alt="Premium Teas" onerror="this.src='/images/C2.jpg';" />
                        <div class="badge-circle-green">UP TO<br />50%</div>
                    </div>
                    <div class="dark-card-body">
                        <h3 class="offer-headline">20% Off on Premium Teas Bonanza - Flat 20% Off!</h3>
                        <p class="offer-subtext">Get 20% off all our premium Green teas! 100% healthy, raw &amp; fresh!</p>
                        <a href="Tea.aspx" class="btn-shop-green">Shop Now</a>
                    </div>
                </div>

                <!-- Card 2: BUY 1 GET 1 FREE -->
                <div class="dark-offer-card">
                    <div class="offer-card-thumb">
                        <img src='<%= ResolveUrl("~/images/T1.jpg") %>' alt="Organic Matcha" onerror="this.src='/images/T1.jpg';" />
                    </div>
                    <div class="dark-card-body">
                        <h3 class="offer-headline">Buy 1 Get 1 Free Organic Matcha</h3>
                        <p class="offer-subtext">Stock up on authentic ceremonial grade organic Matcha. Limited time offer!</p>
                        <a href="Tea.aspx" class="btn-shop-green">Shop Now</a>
                    </div>
                </div>

                <!-- Card 3: NEW ARRIVAL OFFER -->
                <div class="dark-offer-card">
                    <div class="offer-card-thumb">
                        <img src='<%= ResolveUrl("~/images/T2.jpg") %>' alt="Single Origin Coffee" onerror="this.src='/images/T2.jpg';" />
                        <div class="badge-tag-yellow">NEW!</div>
                    </div>
                    <div class="dark-card-body">
                        <h3 class="offer-headline">New Arrival Offer Single Origin Coffee</h3>
                        <p class="offer-subtext">Try our newest Ethiopian Yirgacheffe beans at a special introductory price.</p>
                        <a href="Coffee.aspx" class="btn-shop-green">Shop Now</a>
                    </div>
                </div>

                <!-- Card 4: 15% OFF TEAPOTS & MUGS -->
                <div class="dark-offer-card">
                    <div class="offer-card-thumb">
                        <img src='<%= ResolveUrl("~/images/T4.jpg") %>' alt="Teapots & Mugs" onerror="this.src='/images/T4.jpg';" />
                        <div class="badge-strip-red">Spring Special</div>
                    </div>
                    <div class="dark-card-body">
                        <h3 class="offer-headline">15% Off All Teapots &amp; Mugs</h3>
                        <p class="offer-subtext">Upgrade your brewing experience with our premium accessories.</p>
                        <a href="Tea.aspx" class="btn-shop-green">Shop Now</a>
                    </div>
                </div>

            </div>

        </div>
    </div>
</asp:Content>