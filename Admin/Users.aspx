<%@ Page Title="Registered Users" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .users-container {
            padding: 8px 16px 30px;
            font-family: Arial, Helvetica, sans-serif;
        }

        /* Top Add User Button */
        .btn-add-user {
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

        .btn-add-user:hover {
            background-color: #1557b0;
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

        .users-table td {
            padding: 16px 14px;
            font-size: 13px;
            color: #333d4b;
            vertical-align: middle;
            white-space: nowrap;
        }

        .users-table td.col-id {
            font-weight: 700;
            color: #1c222b;
        }

        /* Square Profile Thumbnail */
        .profile-thumb {
            width: 36px;
            height: 36px;
            object-fit: cover;
            border-radius: 4px;
            background-color: #e2e8f0;
            display: block;
            border: 1px solid #cbd5e1;
        }

        /* Green Update Button */
        .btn-update-action {
            display: inline-block;
            background-color: #15803d;
            color: #ffffff !important;
            padding: 7px 22px;
            font-size: 12px;
            font-weight: 600;
            border-radius: 4px;
            text-align: center;
            border: none;
            cursor: pointer;
            text-decoration: none;
            transition: opacity 0.2s ease;
        }

        .btn-update-action:hover {
            opacity: 0.9;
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

        html[data-bs-theme="dark"] .profile-thumb {
            border-color: #495057;
            background-color: #343a40;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="users-container">
        <!-- Add User Top Button -->
        <asp:HyperLink
            ID="lnkAddUser"
            runat="server"
            NavigateUrl="~/Admin/AddUser.aspx"
            CssClass="btn-add-user">
            Add User
        </asp:HyperLink>

        <!-- Main Card Section -->
        <div class="users-card">
            <h2 class="users-title">Users</h2>
            <p class="users-subtitle">Below mentioned users are our customers</p>

            <div class="users-table-responsive">
                <table class="users-table">
                    <thead>
                        <tr>
                            <th style="width: 5%;">Id</th>
                            <th style="width: 10%;">Profile Picture</th>
                            <th style="width: 12%;">First_name</th>
                            <th style="width: 12%;">Last_name</th>
                            <th style="width: 23%;">Email</th>
                            <th style="width: 13%;">Phone_number</th>
                            <th style="width: 10%;">Address</th>
                            <th style="width: 8%;">Status</th>
                            <th style="width: 7%;">Update</th>
                        </tr>
                    </thead>
                    <tbody>
                        
                        <!-- Existing Data Row 1: Sujal Desai -->
                        <tr>
                            <td class="col-id">1</td>
                            <td>
                                <img src="<%= ResolveUrl("~/images/Sujal.jpeg") %>"
                                     class="profile-thumb"
                                     alt="Profile"
                                     onerror="this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\'http://www.w3.org/2000/svg\' width=\'36\' height=\'36\' fill=\'%2394a3b8\' viewBox=\'0 0 24 24\'><rect width=\'24\' height=\'24\' fill=\'%23e2e8f0\'/><circle cx=\'12\' cy=\'8\' r=\'4\'/><path d=\'M4 20c0-4 4-6 8-6s8 2 8 6\'/></svg>';" />
                            </td>
                            <td>Sujal</td>
                            <td>Desai</td>
                            <td>sujal@example.com</td>
                            <td>9876543210</td>
                            <td>Rajkot</td>
                            <td>Active</td>
                            <td>
                                <a href="<%= ResolveUrl("~/Admin/UpdateUser.aspx?id=1") %>"
                                   class="btn-update-action">Update</a>
                            </td>
                        </tr>

                        <!-- Existing Data Row 2: Shreyu Ghodasara -->
                        <tr>
                            <td class="col-id">2</td>
                            <td>
                                <img src="<%= ResolveUrl("~/images/Shreyu.png") %>"
                                     class="profile-thumb"
                                     alt="Profile"
                                     onerror="this.onerror=null;this.src='data:image/svg+xml;utf8,<svg xmlns=\'http://www.w3.org/2000/svg\' width=\'36\' height=\'36\' fill=\'%2394a3b8\' viewBox=\'0 0 24 24\'><rect width=\'24\' height=\'24\' fill=\'%23e2e8f0\'/><circle cx=\'12\' cy=\'8\' r=\'4\'/><path d=\'M4 20c0-4 4-6 8-6s8 2 8 6\'/></svg>';" />
                            </td>
                            <td>Shreyu</td>
                            <td>Ghodasara</td>
                            <td>shreyu@example.com</td>
                            <td>9876543211</td>
                            <td>Rajkot</td>
                            <td>Active</td>
                            <td>
                                <a href="<%= ResolveUrl("~/Admin/UpdateUser.aspx?id=2") %>"
                                   class="btn-update-action">Update</a>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>