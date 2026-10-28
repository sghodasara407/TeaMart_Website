<%@ Page Title="Orders" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .orders-wrapper {
            padding: 10px 15px;
        }

        .orders-card {
            background: #ffffff;
            border-radius: 14px;
            padding: 28px 36px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
        }

        .orders-title {
            font-size: 20px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 6px 0;
            font-family: Arial, sans-serif;
        }

        .orders-subtitle {
            font-size: 13px;
            color: #8c97a7;
            margin: 0 0 26px 0;
            font-weight: 400;
        }

        .orders-table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .orders-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
            font-family: Arial, sans-serif;
        }

        .orders-table thead tr {
            border-bottom: 1px solid #edf0f2;
        }

        .orders-table th {
            padding: 12px 14px 16px 14px;
            font-size: 11.5px;
            font-weight: 700;
            color: #1c222b;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .orders-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .orders-table td {
            padding: 20px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
        }

        .orders-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        /* Status Colors */
        .status-pending {
            color: #f87171;
            font-weight: 500;
            font-size: 13px;
        }

        .status-completed {
            color: #16a34a;
            font-weight: 500;
            font-size: 13px;
        }

        /* Dark Theme Support */
        html[data-bs-theme="dark"] .orders-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        }
        html[data-bs-theme="dark"] .orders-title {
            color: #f8fafc;
        }
        html[data-bs-theme="dark"] .orders-subtitle {
            color: #94a3b8;
        }
        html[data-bs-theme="dark"] .orders-table th {
            color: #e2e8f0;
            border-bottom-color: #3e444a;
        }
        html[data-bs-theme="dark"] .orders-table td {
            color: #cbd5e1;
            border-bottom-color: #343a40;
        }
        html[data-bs-theme="dark"] .orders-table td.col-id {
            color: #f8fafc;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="orders-wrapper">
        <div class="orders-card">
            <h2 class="orders-title">Orders</h2>
            <p class="orders-subtitle">Here is the all orders of footware items.</p>

            <div class="orders-table-responsive">
                <table class="orders-table">
                    <thead>
                        <tr>
                            <th style="width: 7%;">#</th>
                            <th style="width: 25%;">PRODUCTS</th>
                            <th style="width: 20%;">QUANTITY</th>
                            <th style="width: 18%;">PRICE</th>
                            <th style="width: 18%;">TOTAL</th>
                            <th style="width: 12%;">STATUS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td class="col-id">28</td>
                            <td>Mango</td>
                            <td>2</td>
                            <td>300</td>
                            <td>300.00</td>
                            <td><span class="status-pending">Pending</span></td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>