<%@ Page Title="Contacts" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeBehind="Contacte.aspx.cs" Inherits="TeaMart.Admin.Contacte" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .contact-card {
            background: #ffffff;
            border-radius: 8px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.08);
            padding: 28px 32px;
            margin: 20px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
        }

        .contact-title {
            font-size: 20px;
            font-weight: 600;
            color: #2b354f;
            margin-bottom: 6px;
        }

        .contact-subtitle {
            font-size: 13px;
            color: #7d879c;
            margin-bottom: 25px;
        }

        .contact-table {
            width: 100%;
            border-collapse: collapse;
        }

        .contact-table th {
            font-size: 13px;
            font-weight: 700;
            color: #2b354f;
            padding: 12px 16px;
            border-bottom: 1px solid #eef1f6;
            text-align: left;
        }

        .contact-table td {
            font-size: 13px;
            color: #4b566b;
            padding: 16px 16px;
            border-bottom: 1px solid #f0f3f7;
            vertical-align: middle;
        }

        .contact-table tr:last-child td {
            border-bottom: none;
        }

        .col-id {
            font-weight: 700;
            color: #2b354f;
            width: 6%;
        }

        .col-name {
            width: 22%;
            line-height: 1.4;
        }

        .col-email {
            width: 28%;
        }

        .col-msg {
            width: 24%;
        }

        .col-status {
            width: 10%;
        }

        .col-action {
            width: 10%;
            text-align: right;
        }

        .badge-pending {
            background-color: #fef3c7;
            color: #92400e;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 600;
        }

        .badge-replied {
            background-color: #d1fae5;
            color: #065f46;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 600;
        }

        .btn-reply {
            background-color: #00b67a;
            color: #ffffff !important;
            border: none;
            padding: 6px 18px;
            font-size: 12px;
            font-weight: 500;
            border-radius: 4px;
            text-decoration: none;
            display: inline-block;
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .btn-reply:hover {
            background-color: #009966;
            text-decoration: none;
        }

        .table-responsive-wrapper {
            width: 100%;
            overflow-x: auto;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container-fluid px-3">
        <div class="contact-card">
            
            <div class="contact-title">Contacts</div>
            <div class="contact-subtitle">Here is all problem of customers are shown below!!</div>

            <div class="table-responsive-wrapper">
                <table class="contact-table">
                    <thead>
                        <tr>
                            <th class="col-id">#</th>
                            <th class="col-name">Name</th>
                            <th class="col-email">Email</th>
                            <th class="col-msg">Message</th>
                            <th class="col-status">Status</th>
                            <th class="col-action">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptContacts" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="col-id"><%# Eval("Id") %></td>
                                    <td class="col-name"><%# Eval("First_Name").ToString().Trim() %></td>
                                    <td class="col-email"><%# Eval("Email").ToString().Trim() %></td>
                                    <td class="col-msg"><%# Eval("Your_Message") %></td>
                                    <td class="col-status">
                                        <span class='<%# Eval("Status").ToString().Trim().Equals("Replied", StringComparison.OrdinalIgnoreCase) ? "badge-replied" : "badge-pending" %>'>
                                            <%# Eval("Status") != DBNull.Value && !string.IsNullOrWhiteSpace(Eval("Status").ToString()) ? Eval("Status").ToString().Trim() : "Pending" %>
                                        </span>
                                    </td>
                                    <td class="col-action">
                                        <a href='Contact_reply.aspx?id=<%# Eval("Id") %>' class="btn-reply">Reply</a>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>

                        <tr id="trNoContacts" runat="server" visible="false">
                            <td colspan="6" style="text-align: center; padding: 20px; color: #7d879c;">
                                No customer inquiries found.
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>

        </div>
    </div>
</asp:Content>