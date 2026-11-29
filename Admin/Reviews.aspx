<%@ Page Title="Customer Reviews" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="Reviews.aspx.cs" Inherits="TeaMart.Admin.Reviews" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .reviews-container {
            padding: 8px 16px 30px;
        }

        .page-heading {
            font-size: 20px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 22px 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* Top 2 Cards Grid */
        .reviews-stats-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 26px;
        }

        /* Left Banner Card (Light Blue) */
        .welcome-review-card {
            background-color: #cfe2ff;
            border-radius: 12px;
            padding: 28px 32px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .welcome-review-card h2 {
            font-size: 22px;
            font-weight: 700;
            line-height: 1.35;
            color: #1e293b;
            margin: 0 0 10px 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        .welcome-review-card p {
            margin: 0;
            font-size: 13px;
            color: #64748b;
            font-weight: 500;
        }

        /* Right Stat Card (Average Rating) */
        .rating-stat-card {
            background: #ffffff;
            border-radius: 12px;
            padding: 28px 32px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .rating-number-wrap {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 28px;
            font-weight: 700;
            color: #111827;
            margin-bottom: 6px;
        }

        .rating-star-icon {
            color: #ffc107;
            font-size: 24px;
            line-height: 1;
        }

        .rating-stat-card .label {
            font-size: 13px;
            color: #64748b;
            margin: 0;
            font-weight: 500;
        }

        /* Reviews Table Card */
        .reviews-table-card {
            background: #ffffff;
            border-radius: 12px;
            padding: 28px 34px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
        }

        .table-heading {
            font-size: 18px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 5px 0;
            font-family: Arial, Helvetica, sans-serif;
        }

        .table-subheading {
            font-size: 12.5px;
            color: #8c97a7;
            margin: 0 0 24px 0;
        }

        .reviews-table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .reviews-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
            font-family: Arial, Helvetica, sans-serif;
        }

        .reviews-table thead tr {
            border-bottom: 1px solid #edf0f2;
        }

        .reviews-table th {
            padding: 12px 16px 16px 16px;
            font-size: 12.5px;
            font-weight: 700;
            color: #1c222b;
            white-space: nowrap;
        }

        .reviews-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .reviews-table tbody tr:hover {
            background-color: #f8fafc;
        }

        .reviews-table td {
            padding: 18px 16px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
        }

        .reviews-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        /* Star Rating in Table */
        .star-rating-wrap {
            color: #ffc107;
            font-size: 15px;
            letter-spacing: 2px;
            white-space: nowrap;
        }

        /* Dark Theme Support */
        html[data-bs-theme="dark"] .page-heading,
        html[data-bs-theme="dark"] .table-heading,
        html[data-bs-theme="dark"] .reviews-table td.col-id {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .rating-stat-card,
        html[data-bs-theme="dark"] .reviews-table-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .rating-number-wrap {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .reviews-table th {
            color: #e2e8f0;
            border-bottom-color: #3e444a;
        }

        html[data-bs-theme="dark"] .reviews-table td {
            color: #cbd5e1;
            border-bottom-color: #343a40;
        }

        html[data-bs-theme="dark"] .reviews-table tbody tr:hover {
            background-color: #32383e;
        }

        html[data-bs-theme="dark"] .welcome-review-card {
            background-color: #1e293b;
        }

        html[data-bs-theme="dark"] .welcome-review-card h2 {
            color: #93c5fd;
        }

        html[data-bs-theme="dark"] .welcome-review-card p,
        html[data-bs-theme="dark"] .rating-stat-card .label,
        html[data-bs-theme="dark"] .table-subheading {
            color: #94a3b8;
        }

        @media (max-width: 768px) {
            .reviews-stats-grid {
                grid-template-columns: 1fr;
            }
            .reviews-table-card,
            .welcome-review-card,
            .rating-stat-card {
                padding: 20px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="reviews-container">
        <!-- Title -->
        <h1 class="page-heading">TeaMart's Ratings and Reviews</h1>

        <!-- Top Row Cards -->
        <div class="reviews-stats-grid">
            <!-- Left Card -->
            <div class="welcome-review-card">
                <h2>This is our Ratings<br />and Reviews.</h2>
                <p>Admin Panel</p>
            </div>

            <!-- Right Card -->
            <div class="rating-stat-card">
                <div class="rating-number-wrap">
                    <asp:Label ID="lblAverageRating" runat="server" Text="0.0"></asp:Label>
                    <span class="rating-star-icon">&#9733;</span>
                </div>
                <p class="label">Average Rating (<asp:Literal ID="litTotalReviews" runat="server" Text="0" /> reviews)</p>
            </div>
        </div>

        <!-- Table Card -->
        <div class="reviews-table-card">
            <h3 class="table-heading">TeaMart's Ratings and Reviews</h3>
            <p class="table-subheading">All customer ratings and reviews from the Reviews table.</p>

            <asp:Label ID="lblError" runat="server" Visible="false" CssClass="d-block mb-3 text-danger fw-bold" Font-Size="13px" />

            <div class="reviews-table-responsive">
                <table class="reviews-table">
                    <thead>
                        <tr>
                            <th style="width: 7%;">Id</th>
                            <th style="width: 24%;">Email</th>
                            <th style="width: 20%;">Products</th>
                            <th style="width: 15%;">Ratings</th>
                            <th style="width: 22%;">Reviews</th>
                            <th style="width: 12%;">Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptReviews" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="col-id"><%# Eval("Id") %></td>
                                    <td><%#: Eval("UserEmail") %></td>
                                    <td><%#: GetSafeText(Eval("ProductName"), "-") %></td>
                                    <td>
                                        <span class="star-rating-wrap">
                                            <%# RenderStars(Eval("Rating")) %>
                                        </span>
                                    </td>
                                    <td><%#: GetSafeText(Eval("ReviewText"), "No comment") %></td>
                                    <td><%# FormatDate(Eval("Created_at")) %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>

                        <asp:PlaceHolder ID="phNoData" runat="server" Visible="false">
                            <tr>
                                <td colspan="6" style="text-align: center; color: #8c97a7; padding: 25px;">
                                    No reviews found
                                </td>
                            </tr>
                        </asp:PlaceHolder>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>