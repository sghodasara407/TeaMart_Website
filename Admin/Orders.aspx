<%@ Page Title="Orders" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeBehind="Orders.aspx.cs" Inherits="TeaMart.Admin.Orders" %>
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
            white-space: nowrap;
        }

        .orders-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .orders-table tbody tr:hover {
            background-color: #f8fafc;
        }

        .orders-table td {
            padding: 18px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
        }

        .orders-table td.col-id {
            font-weight: 700;
            color: #1c222b;
            white-space: nowrap;
        }

        /* Status Colors */
        .status-pending {
            color: #ef4444;
            font-weight: 600;
            font-size: 13px;
        }

        .status-completed {
            color: #16a34a;
            font-weight: 600;
            font-size: 13px;
        }

        .empty-row {
            text-align: center;
            padding: 30px 14px !important;
            color: #8c97a7;
            font-size: 13.5px;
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
        html[data-bs-theme="dark"] .orders-table tbody tr:hover {
            background-color: #32383e;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="orders-wrapper">
        <div class="orders-card">
            <h2 class="orders-title">Orders</h2>
            <p class="orders-subtitle">Here are all the orders from TeaMart customers.</p>

            <asp:Label ID="lblError" runat="server" Visible="false" CssClass="d-block mb-3 text-danger fw-bold" Font-Size="13px" />

            <div class="orders-table-responsive">
                <table class="orders-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>EMAIL</th>
                            <th>ADDRESS</th>
                            <th>PINCODE</th>
                            <th>PRODUCTS</th>
                            <th>QUANTITY</th>
                            <th>PRICE</th>
                            <th>TOTAL</th>
                            <th>DATE</th>
                            <th>STATUS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptOrders" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="col-id"><%# Eval("id") %></td>
                                    <td><%#: Eval("email") %></td>
                                    <td><%#: Eval("address") %></td>
                                    <td><%#: Eval("pincode") %></td>
                                    <td><%#: Eval("products_name") %></td>
                                    <td><%#: Eval("quantity") %></td>
                                    <td><%#: Eval("price") %></td>
                                    <td>&#8377;<%# FormatAmount(Eval("total_payment")) %></td>
                                    <td><%# FormatDate(Eval("created_at")) %></td>
                                    <td>
                                        <span class='<%# GetStatusClass(Eval("status")) %>'>
                                            <%#: GetStatusText(Eval("status")) %>
                                        </span>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>

                        <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                            <tr>
                                <td colspan="10" class="empty-row">No orders found.</td>
                            </tr>
                        </asp:PlaceHolder>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>