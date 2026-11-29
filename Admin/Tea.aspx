<%@ Page Title="" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="Tea.aspx.cs" Inherits="TeaMart.Admin.Tea" %>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .tea-page {
            width: 100%;
            padding: 20px;
            box-sizing: border-box;
        }

        .tea-page .add-tea-btn {
            display: inline-block;
            padding: 9px 16px;
            margin-bottom: 15px;
            color: #fff;
            background: #0d6efd;
            border: 1px solid #0d6efd;
            border-radius: 5px;
            text-decoration: none;
            font-size: 14px;
        }

        .tea-page .add-tea-btn:hover {
            background: #0b5ed7;
            color: #fff;
        }

        .tea-page .status-msg {
            display: block;
            padding: 10px 14px;
            margin-bottom: 15px;
            border-radius: 6px;
            font-size: 14px;
        }

        .tea-page .status-success {
            color: #0f5132;
            background: #d1e7dd;
            border: 1px solid #badbcc;
        }

        .tea-page .status-error {
            color: #842029;
            background: #f8d7da;
            border: 1px solid #f5c2c7;
        }

        .tea-page .tea-card {
            background: #fff;
            border: 0;
            border-radius: 8px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
            overflow: hidden;
        }

        .tea-page .card-header {
            padding: 18px 20px;
            background: #fff;
            border-bottom: 1px solid #dee2e6;
        }

        .tea-page .card-title {
            margin: 0 0 5px;
            color: #212529;
            font-size: 20px;
            font-weight: 600;
        }

        .tea-page .card-subtitle {
            color: #6c757d;
            font-size: 13px;
        }

        .tea-page .card-body {
            padding: 20px;
        }

        .tea-page .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .tea-page .tea-table {
            width: 100%;
            margin-bottom: 0;
            border-collapse: collapse;
            vertical-align: middle;
        }

        .tea-page .tea-table th {
            padding: 13px 12px;
            background: #f8f9fa;
            color: #343a40;
            border-bottom: 2px solid #dee2e6;
            text-align: left;
            white-space: nowrap;
            font-size: 14px;
            font-weight: 600;
        }

        .tea-page .tea-table td {
            padding: 12px;
            border-bottom: 1px solid #dee2e6;
            color: #495057;
            font-size: 14px;
        }

        .tea-page .tea-table tbody tr:hover {
            background: #f8faff;
        }

        .tea-page .tea-table tbody tr:last-child td {
            border-bottom: none;
        }

        .tea-page .tea-image {
            width: 75px;
            height: 65px;
            object-fit: cover;
            border-radius: 6px;
            border: 1px solid #e9ecef;
            display: block;
        }

        .tea-page .no-image {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 75px;
            height: 65px;
            background: #f1f3f5;
            color: #6c757d;
            border-radius: 6px;
            border: 1px solid #e9ecef;
            font-size: 11px;
            text-align: center;
        }

        .tea-page .empty-row {
            text-align: center;
            color: #6c757d;
            padding: 25px 12px !important;
        }

        .tea-page .btn-action {
            display: inline-block;
            padding: 7px 12px;
            border-radius: 5px;
            text-decoration: none;
            color: #fff;
            border: 1px solid transparent;
            font-size: 13px;
            cursor: pointer;
            white-space: nowrap;
        }

        .tea-page .btn-update {
            background: #198754;
            border-color: #198754;
        }

        .tea-page .btn-update:hover {
            background: #157347;
            color: #fff;
        }

        .tea-page .btn-delete {
            background: #dc3545;
            border-color: #dc3545;
        }

        .tea-page .btn-delete:hover {
            background: #bb2d3b;
            color: #fff;
        }

        @media (max-width: 768px) {
            .tea-page {
                padding: 12px;
            }

            .tea-page .card-body {
                padding: 10px;
            }

            .tea-page .tea-table th,
            .tea-page .tea-table td {
                padding: 9px;
                font-size: 12px;
            }

            .tea-page .tea-image,
            .tea-page .no-image {
                width: 60px;
                height: 55px;
            }
        }

        @media (max-width: 576px) {
            .tea-page .add-tea-btn {
                width: 100%;
                text-align: center;
                box-sizing: border-box;
            }
        }
    </style>

    <script type="text/javascript">
function confirmTeaDelete() {
    return confirm('Are you sure you want to delete this tea item?');
}
</script>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">

    <main class="tea-page">

        <a href="<%= ResolveUrl("~/Admin/AddTea.aspx") %>" class="add-tea-btn">
            + Add New Tea
        </a>

        <asp:Label
            ID="lblMessage"
            runat="server"
            Visible="false"
            EnableViewState="false" />

        <div class="tea-card">

            <div class="card-header">
                <h5 class="card-title">Tea</h5>
                <div class="card-subtitle">
                    Here are all available tea products!
                </div>
            </div>

            <div class="card-body">

                <div class="table-responsive">

                    <table class="tea-table">

                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Image</th>
                                <th>Name</th>
                                <th>Description</th>
                                <th>Price</th>
                                <th>Qty</th>
                                <th>Update</th>
                                <th>Delete</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rptTea" runat="server" OnItemCommand="rptTea_ItemCommand">
                                <ItemTemplate>
                                    <tr>
                                        <td><%# Container.ItemIndex + 1 %></td>
                                        <td>
                                            <asp:PlaceHolder runat="server" Visible='<%# HasImage(Eval("Image")) %>'>
                                                <img src='<%# GetImageUrl(Eval("Image")) %>'
                                                    alt='<%#: FormatText(Eval("Name")) %>'
                                                    class="tea-image" />
                                            </asp:PlaceHolder>
                                            <asp:PlaceHolder runat="server" Visible='<%# !HasImage(Eval("Image")) %>'>
                                                <span class="no-image">No Image</span>
                                            </asp:PlaceHolder>
                                        </td>
                                        <td><%#: FormatText(Eval("Name")) %></td>
                                        <td><%#: FormatText(Eval("Description")) %></td>
                                        <td>&#8377;<%#: FormatPrice(Eval("Price")) %></td>
                                        <td><%#: FormatText(Eval("qty")) %></td>
                                        <td>
                                            <a href='<%# ResolveUrl("~/Admin/UpdateTea.aspx?id=" + Eval("Id")) %>'
                                                class="btn-action btn-update">Update</a>
                                        </td>
                                        <td>
                                            <asp:LinkButton
                                                ID="btnDelete"
                                                runat="server"
                                                CssClass="btn-action btn-delete"
                                                CommandName="DeleteTea"
                                                CommandArgument='<%# Eval("Id") %>'
                                                OnClientClick="return confirmTeaDelete();">Delete</asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>

                            <asp:PlaceHolder ID="phNoData" runat="server" Visible="false">
                                <tr>
                                    <td colspan="8" class="empty-row">No tea products found. Click "+ Add New Tea" to add one.</td>
                                </tr>
                            </asp:PlaceHolder>
                        </tbody>

                    </table>

                </div>

            </div>

        </div>

    </main>
</asp:Content>
