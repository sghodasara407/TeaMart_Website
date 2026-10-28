<%@ Page Title="Offers" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .offers-container {
            padding: 8px 16px 30px;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* Top Add Button */
        .btn-add-offer {
            display: inline-block;
            background-color: #1a73e8;
            color: #ffffff !important;
            padding: 9px 20px;
            font-size: 13px;
            font-weight: 500;
            border-radius: 6px;
            text-decoration: none;
            border: none;
            cursor: pointer;
            margin-bottom: 24px;
            box-shadow: 0 1px 3px rgba(26, 115, 232, 0.3);
            transition: background-color 0.2s ease;
        }

        .btn-add-offer:hover {
            background-color: #1557b0;
        }

        /* Main Offers Card */
        .offers-card {
            background: #ffffff;
            border-radius: 12px;
            padding: 28px 34px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
        }

        .offers-title {
            font-size: 20px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 5px 0;
        }

        .offers-subtitle {
            font-size: 12.5px;
            color: #8c97a7;
            margin: 0 0 24px 0;
            font-weight: 400;
        }

        /* Table Design */
        .offers-table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .offers-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        .offers-table thead tr {
            border-bottom: 1px solid #edf0f2;
        }

        .offers-table th {
            padding: 12px 14px 16px 14px;
            font-size: 12px;
            font-weight: 700;
            color: #1c222b;
            white-space: nowrap;
        }

        .offers-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .offers-table td {
            padding: 16px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
        }

        .offers-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        /* Table Thumbnail */
        .offer-thumbnail {
            width: 65px;
            height: 48px;
            object-fit: cover;
            border-radius: 4px;
            border: 1px solid #e2e8f0;
            display: block;
        }

        /* Action Buttons */
        .btn-action {
            display: inline-block;
            padding: 6px 16px;
            font-size: 11.5px;
            font-weight: 600;
            border-radius: 4px;
            text-align: center;
            border: none;
            cursor: pointer;
            text-decoration: none;
            color: #ffffff !important;
            transition: opacity 0.2s ease;
        }

        .btn-action:hover {
            opacity: 0.9;
        }

        .btn-update {
            background-color: #15803d;
        }

        .btn-delete {
            background-color: #dc2626;
        }

        /* Dark Theme Support */
        html[data-bs-theme="dark"] .offers-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .offers-title,
        html[data-bs-theme="dark"] .offers-table td.col-id {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .offers-subtitle {
            color: #94a3b8;
        }

        html[data-bs-theme="dark"] .offers-table th {
            color: #e2e8f0;
            border-bottom-color: #3e444a;
        }

        html[data-bs-theme="dark"] .offers-table td {
            color: #cbd5e1;
            border-bottom-color: #343a40;
        }

        html[data-bs-theme="dark"] .offer-thumbnail {
            border-color: #495057;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="offers-container">
        <!-- Top Add Button -->
        <a href="Add_offers.aspx" class="btn-add-offer">Add new offer</a>

        <!-- Main Card -->
        <div class="offers-card">
            <h2 class="offers-title">Offers</h2>
            <p class="offers-subtitle">Here is all available Offers on footwears!!</p>

            <div class="offers-table-responsive">
                <table class="offers-table">
                    <thead>
                        <tr>
                            <th style="width: 5%;">#</th>
                            <th style="width: 10%;">Image</th>
                            <th style="width: 18%;">Title</th>
                            <th style="width: 22%;">Description</th>
                            <th style="width: 9%;">Discount</th>
                            <th style="width: 10%;">Valid From</th>
                            <th style="width: 10%;">Valid To</th>
                            <th style="width: 8%;">Upadate</th>
                            <th style="width: 8%;">Delete</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td class="col-id">1</td>
                            <td>
                                <img src='<%= ResolveUrl("~/images/T1.jpg") %>' 
                                     class="offer-thumbnail" 
                                     alt="Offer Image" 
                                     />
                            </td>
                            <td>Buy 1kg get 200gm!!</td>
                            <td>Buy 1kg get 200gm extra!!</td>
                            <td>5</td>
                            <td>hello</td>
                            <td>hello</td>
                            <td>
                                <a href="Update_offers.aspx?id=1" class="btn-action btn-update">Update</a>
                            </td>
                            <td>
                                <a href="Delete_offers.aspx?id=1" class="btn-action btn-delete" onclick="return confirm('Are you sure you want to delete this offer?');">Delete</a>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>