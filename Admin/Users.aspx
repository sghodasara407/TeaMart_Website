<%@ Page Title="Registered Users" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="Users.aspx.cs" Inherits="TeaMart.Admin.Users" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .users-container {
            padding: 8px 16px 30px;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* Main Users Card */
        .users-card {
            background: #ffffff;
            border-radius: 12px;
            padding: 28px 34px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
        }

        .users-title {
            font-size: 20px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 5px 0;
        }

        .users-subtitle {
            font-size: 12.5px;
            color: #8c97a7;
            margin: 0 0 24px 0;
            font-weight: 400;
        }

        /* Table Responsive & Design */
        .users-table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .users-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        .users-table thead tr {
            border-bottom: 1px solid #edf0f2;
        }

        .users-table th {
            padding: 12px 14px 16px 14px;
            font-size: 12px;
            font-weight: 700;
            color: #1c222b;
            white-space: nowrap;
        }

        .users-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .users-table tbody tr:hover {
            background-color: #f8fafc;
        }

        .users-table td {
            padding: 15px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
            white-space: nowrap;
        }

        .users-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        /* Status Badges */
        .badge-status {
            display: inline-block;
            padding: 4px 10px;
            font-size: 11.5px;
            font-weight: 700;
            border-radius: 5px;
        }

        .badge-active {
            background-color: #dcfce7;
            color: #15803d;
        }

        .badge-inactive {
            background-color: #fee2e2;
            color: #b91c1c;
        }

        .empty-row {
            text-align: center;
            padding: 30px 14px !important;
            color: #8c97a7;
            font-size: 13.5px;
        }

        /* Dark Theme Support */
        html[data-bs-theme="dark"] .users-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .users-title,
        html[data-bs-theme="dark"] .users-table td.col-id {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .users-subtitle {
            color: #94a3b8;
        }

        html[data-bs-theme="dark"] .users-table th {
            color: #e2e8f0;
            border-bottom-color: #3e444a;
        }

        html[data-bs-theme="dark"] .users-table td {
            color: #cbd5e1;
            border-bottom-color: #343a40;
        }

        html[data-bs-theme="dark"] .users-table tbody tr:hover {
            background-color: #32383e;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="users-container">

        <!-- Main Card Section -->
        <div class="users-card">
            <h2 class="users-title">Registered Users</h2>
            <p class="users-subtitle">All registered customers from the Register table</p>

            <asp:Label ID="lblError" runat="server" Visible="false" CssClass="d-block mb-3 text-danger fw-bold" Font-Size="13px" />

            <div class="users-table-responsive">
                <table class="users-table">
                    <thead>
                        <tr>
                            <th>Id</th>
                            <th>First Name</th>
                            <th>Last Name</th>
                            <th>Email</th>
                            <th>Password</th>
                            <th>Phone Number</th>
                            <th>Pincode</th>
                            <th>Address</th>
                            <th>Status</th>                    
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptUsers" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="col-id"><%# Eval("Id") %></td>
                                    <td><%#: Eval("First_Name") %></td>
                                    <td><%#: Eval("Last_Name") %></td>
                                    <td><%#: Eval("Email") %></td>
                                    <td><%#: Eval("Password") %></td>
                                    <td><%#: Eval("Phone_Number") %></td>
                                    <td><%#: Eval("Pincode") %></td>
                                    <td><%#: Eval("Address") %></td>
                                    <td>
                                        <span class='<%# GetStatusClass(Eval("Status")) %>'>
                                            <%#: GetStatusText(Eval("Status")) %>
                                        </span>
                                    </td>                                  
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>

                        <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                            <tr>
                                <td colspan="10" class="empty-row">No registered users found.</td>
                            </tr>
                        </asp:PlaceHolder>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>