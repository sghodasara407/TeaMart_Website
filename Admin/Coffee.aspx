<%@ Page Title="Coffee Management" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="Coffee.aspx.cs" Inherits="TeaMart.Admin.Coffee" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .coffee-container {
            padding: 8px 16px 30px;
            font-family: Arial, Helvetica, sans-serif;
        }

        .btn-add-coffee {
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

        .btn-add-coffee:hover {
            background-color: #1557b0;
        }

        .coffee-card {
            background: #ffffff;
            border-radius: 12px;
            padding: 28px 34px;
            box-shadow: 0 1px 4px rgba(0, 0, 0, 0.04);
            border: 1px solid #f1f3f5;
        }

        .coffee-title {
            font-size: 20px;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 5px 0;
        }

        .coffee-subtitle {
            font-size: 12.5px;
            color: #8c97a7;
            margin: 0 0 24px 0;
            font-weight: 400;
        }

        .status-msg {
            display: block;
            margin-bottom: 16px;
            padding: 10px 14px;
            border-radius: 6px;
            font-size: 13px;
            font-weight: 600;
        }

        .status-success {
            background-color: #ecfdf5;
            color: #15803d;
            border: 1px solid #bbf7d0;
        }

        .status-error {
            background-color: #fef2f2;
            color: #dc2626;
            border: 1px solid #fee2e2;
        }

        .coffee-table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .coffee-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

        .coffee-table thead tr {
            border-bottom: 1px solid #edf0f2;
        }

        .coffee-table th {
            padding: 12px 14px 16px 14px;
            font-size: 12px;
            font-weight: 700;
            color: #1c222b;
            white-space: nowrap;
        }

        .coffee-table tbody tr {
            border-bottom: 1px solid #f8f9fa;
        }

        .coffee-table td {
            padding: 16px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
        }

        .coffee-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        .coffee-thumbnail {
            width: 60px;
            height: 50px;
            object-fit: cover;
            border-radius: 4px;
            border: 1px solid #e2e8f0;
            display: block;
        }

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

        .no-data-msg {
            text-align: center;
            padding: 28px 14px;
            color: #8c97a7;
            font-size: 14px;
        }

        html[data-bs-theme="dark"] .coffee-card {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .coffee-title,
        html[data-bs-theme="dark"] .coffee-table td.col-id {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .coffee-subtitle,
        html[data-bs-theme="dark"] .no-data-msg {
            color: #94a3b8;
        }

        html[data-bs-theme="dark"] .coffee-table th {
            color: #e2e8f0;
            border-bottom-color: #3e444a;
        }

        html[data-bs-theme="dark"] .coffee-table td {
            color: #cbd5e1;
            border-bottom-color: #343a40;
        }

        html[data-bs-theme="dark"] .coffee-thumbnail {
            border-color: #495057;
        }
    </style>

    <script type="text/javascript">
function confirmCoffeeDelete() {
    return confirm('Are you sure you want to delete this coffee item?');
}
</script>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="coffee-container">

        <asp:HyperLink 
            ID="lnkAddCoffee" 
            runat="server" 
            NavigateUrl="~/Admin/AddCoffee.aspx" 
            CssClass="btn-add-coffee">
            + Add New Coffee
        </asp:HyperLink>

        <div class="coffee-card">
            <h2 class="coffee-title">Coffee</h2>
            <p class="coffee-subtitle">Here are all available coffee products!</p>

            <asp:Label ID="lblMsg" runat="server" CssClass="status-msg" Visible="false" />

            <div class="coffee-table-responsive">
                <table class="coffee-table">
                    <thead>
                        <tr>
                            <th style="width: 5%;">#</th>
                            <th style="width: 10%;">Image</th>
                            <th style="width: 18%;">Name</th>
                            <th style="width: 35%;">Description</th>
                            <th style="width: 10%;">Price</th>
                            <th style="width: 8%;">Qty</th>
                            <th style="width: 7%;">Update</th>
                            <th style="width: 7%;">Delete</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptCoffee" runat="server" OnItemCommand="rptCoffee_ItemCommand">
                            <ItemTemplate>
                                <tr>
                                    <td class="col-id"><%# Container.ItemIndex + 1 %></td>
                                    <td>
                                        <img src='<%# GetImageUrl(Eval("ImageUrl")) %>'
                                             alt='<%# Eval("Name") %>'
                                             class="coffee-thumbnail" />
                                    </td>
                                    <td><%# Eval("Name") %></td>
                                    <td><%# Eval("Description") %></td>
                                    <td>&#8377;<%# Eval("Price", "{0:0.##}") %></td>
                                    <td><%# Eval("Quantity") %></td>
                                    <td>
                                        <a href='<%# ResolveUrl("~/Admin/UpdateCoffee.aspx?id=" + Eval("Id")) %>'
                                           class="btn-action btn-update">
                                            Update
                                        </a>
                                    </td>
                                    <td>
                                        <asp:LinkButton ID="btnDelete" runat="server"
                                            CssClass="btn-action btn-delete"
                                            CommandName="DeleteCoffee"
                                            CommandArgument='<%# Eval("Id") %>'
                                            OnClientClick="return confirmCoffeeDelete();">
                                            Delete
                                        </asp:LinkButton>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>

                <asp:Panel ID="pnlNoData" runat="server" Visible="false" CssClass="no-data-msg">
                    No coffee products found. Click "+ Add New Coffee" to add one.
                </asp:Panel>
            </div>
        </div>

    </div>
</asp:Content>
