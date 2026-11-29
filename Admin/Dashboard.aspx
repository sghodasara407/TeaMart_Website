<%@ Page Language="C#" AutoEventWireup="true" %>

<!DOCTYPE html>
<html lang="en" data-bs-theme="light">
<head runat="server">
    <meta charset="UTF-8" />
    <meta http-equiv="X-UA-Compatible" content="IE=edge" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Admin Dashboard - TeaMart</title>

    <style>
        :root {
            --bg: #f8f9fa;
            --surface: #ffffff;
            --sidebar: #212529;
            --text: #212529;
            --muted: #6c757d;
            --border: #dee2e6;
            --link-hover: #e9ecef;
            --accent: #ff9900;
            --content-bg: #eaedf1;
        }

        html[data-bs-theme="dark"] {
            --bg: #212529;
            --surface: #2b3035;
            --sidebar: #1e2124;
            --text: #e9ecef;
            --muted: #adb5bd;
            --border: #495057;
            --link-hover: #343a40;
            --accent: #ff9900;
            --content-bg: #1a1d20;
        }

        *, *::before, *::after {
            box-sizing: border-box;
        }

        html, body {
            margin: 0;
            min-height: 100%;
        }

        body {
            font-family: Arial, Helvetica, sans-serif;
            font-size: 14px;
            color: var(--text);
            background: var(--content-bg);
            overflow-x: hidden;
        }

        a {
            color: inherit;
            text-decoration: none;
            cursor: pointer;
        }

        button {
            font: inherit;
            cursor: pointer;
        }

        ul {
            list-style: none;
            margin: 0;
            padding: 0;
        }

        .wrapper {
            display: flex;
            align-items: stretch;
            width: 100%;
            min-height: 100vh;
        }

        /* Sidebar Styling */
        #sidebar {
            width: 250px;
            min-width: 250px;
            background: var(--sidebar);
            color: #e9ecef;
            transition: margin-left .3s ease;
            min-height: 100vh;
            z-index: 20;
        }

            #sidebar.collapsed {
                margin-left: -250px;
            }

        .sidebar-logo {
            padding: 22px 24px;
        }

            .sidebar-logo a {
                color: #fff;
                font-size: 22px;
                font-weight: 700;
            }

                .sidebar-logo a:hover {
                    color: var(--accent);
                }

        .sidebar-nav {
            padding: 8px 0 24px;
        }

        .sidebar-item {
            margin: 2px 0;
        }

        a.sidebar-link {
            display: block;
            color: #b0b7be;
            padding: 12px 24px;
            position: relative;
            font-size: 13.5px;
            font-weight: 500;
            transition: background .2s ease, color .2s ease;
        }

            a.sidebar-link:hover, a.sidebar-link.active {
                color: #eab308;
                background: rgba(255, 255, 255, 0.04);
            }

        .sidebar-link[data-toggle="collapse"]::after {
            content: "";
            width: 6px;
            height: 6px;
            border-right: 1.5px solid currentColor;
            border-bottom: 1.5px solid currentColor;
            position: absolute;
            right: 22px;
            top: 17px;
            transform: rotate(45deg);
            transition: transform .2s;
        }

        .sidebar-link[data-toggle="collapse"].expanded::after {
            transform: rotate(225deg);
            top: 19px;
        }

        .sidebar-dropdown {
            display: none;
            background: rgba(0,0,0,.15);
        }

            .sidebar-dropdown.show {
                display: block;
            }

            .sidebar-dropdown .sidebar-link {
                padding-left: 42px;
            }

        /* Main Section */
        .main {
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            min-width: 0;
            width: 100%;
            overflow: hidden;
            background: var(--content-bg);
        }

        /* Topbar */
        .topbar {
            min-height: 58px;
            display: flex;
            align-items: center;
            padding: 10px 28px;
            background: transparent;
            gap: 16px;
        }

        .sidebar-toggle {
            width: 36px;
            height: 36px;
            border: 0;
            border-radius: 5px;
            background: transparent;
            color: var(--text);
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }

            .sidebar-toggle:hover {
                background: rgba(0,0,0,0.06);
            }

        .hamburger, .hamburger::before, .hamburger::after {
            display: block;
            width: 18px;
            height: 2px;
            background: currentColor;
            position: relative;
        }

            .hamburger::before, .hamburger::after {
                content: "";
                position: absolute;
                left: 0;
            }

            .hamburger::before {
                top: -5px;
            }

            .hamburger::after {
                top: 5px;
            }

        .topbar-spacer {
            flex: 1;
        }

        /* Profile Dropdown */
        .profile-wrap {
            position: relative;
        }

        .profile-button {
            display: flex;
            align-items: center;
            border: 0;
            background: transparent;
            cursor: pointer;
            padding: 0;
        }

        .avatar {
            height: 38px;
            width: 38px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid var(--border);
        }

        .dropdown-menu {
            display: none;
            position: absolute;
            top: calc(100% + 8px);
            right: 0;
            min-width: 150px;
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 6px;
            box-shadow: 0 8px 20px rgba(0,0,0,.15);
            padding: 6px 0;
            z-index: 50;
        }

            .dropdown-menu.show {
                display: block;
            }

        .dropdown-item {
            display: block;
            padding: 9px 16px;
            color: var(--text);
            font-size: 13px;
        }

            .dropdown-item:hover {
                background: var(--link-hover);
                color: var(--accent);
            }

        /* Dashboard Content Area */
        .page-content {
            flex: 1;
            padding: 12px 32px 35px;
            color: var(--text);
        }

        .page-header-title {
            font-size: 20px;
            font-weight: 700;
            color: var(--text);
            margin: 0 0 22px 0;
        }

        /* Stats Cards Row */
        .stats-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 26px;
        }

        .welcome-card {
            background-color: #cfe2ff;
            color: #1e293b;
            border-radius: 12px;
            padding: 28px 32px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

            .welcome-card h2 {
                font-size: 23px;
                font-weight: 700;
                margin: 0 0 10px 0;
                line-height: 1.25;
                color: #1e293b;
            }

            .welcome-card p {
                margin: 0;
                font-size: 13px;
                color: #64748b;
            }

        .stat-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 26px 32px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

            .stat-card .amount {
                font-size: 28px;
                font-weight: 700;
                color: var(--text);
                margin-bottom: 4px;
            }

            .stat-card .label {
                font-size: 13px;
                color: var(--muted);
                margin-bottom: 8px;
            }

            .stat-card .trend {
                font-size: 12px;
                font-weight: 600;
                color: #16a34a;
            }

        /* Table Card */
        .table-card {
            background: var(--surface);
            border-radius: 12px;
            padding: 28px 32px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04);
        }

        .table-card-title {
            font-size: 18px;
            font-weight: 700;
            color: var(--text);
            margin: 0 0 4px 0;
        }

        .table-card-subtitle {
            font-size: 12.5px;
            color: var(--muted);
            margin: 0 0 24px 0;
        }

        .table-responsive {
            width: 100%;
            overflow-x: auto;
        }

        .custom-table {
            width: 100%;
            border-collapse: collapse;
            text-align: left;
        }

            .custom-table th {
                padding: 12px 16px;
                font-size: 13px;
                font-weight: 700;
                color: var(--text);
                border-bottom: 1px solid var(--border);
            }

            .custom-table td {
                padding: 18px 16px;
                font-size: 13px;
                color: var(--text);
                border-bottom: 1px solid var(--border);
                vertical-align: middle;
            }

        /* Buttons */
        .btn-action {
            display: inline-block;
            padding: 7px 22px;
            font-size: 12px;
            font-weight: 600;
            border-radius: 5px;
            text-align: center;
            border: none;
            cursor: pointer;
            text-decoration: none;
            color: #ffffff !important;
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

        /* Dark Mode Adjustments */
        html[data-bs-theme="dark"] .welcome-card {
            background-color: #1e293b;
        }

            html[data-bs-theme="dark"] .welcome-card h2 {
                color: #93c5fd;
            }

            html[data-bs-theme="dark"] .welcome-card p {
                color: #94a3b8;
            }

        /* Theme Toggle Float Button */
        .theme-toggle {
            position: fixed;
            right: 0;
            top: 50%;
            transform: translateY(-50%);
            z-index: 30;
            border: 0;
            border-radius: 6px 0 0 6px;
            padding: 12px 14px;
            color: #fff;
            background: var(--accent);
            box-shadow: 0 3px 10px rgba(0,0,0,.2);
        }

            .theme-toggle .theme-icon {
                font-size: 18px;
                line-height: 1;
            }

        .mobile-overlay {
            display: none;
        }

        @media (max-width: 767.98px) {
            #sidebar {
                position: fixed;
                left: 0;
                top: 0;
                bottom: 0;
                margin-left: -250px;
                overflow-y: auto;
            }

                #sidebar.collapsed {
                    margin-left: 0;
                }

            .main {
                width: 100%;
            }

            .page-content {
                padding: 15px;
            }

            .stats-grid {
                grid-template-columns: 1fr;
            }

            body.sidebar-open .mobile-overlay {
                display: block;
                position: fixed;
                inset: 0;
                background: rgba(0,0,0,.48);
                z-index: 10;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="wrapper">
            <!-- Sidebar -->
            <aside id="sidebar">
                <div class="sidebar-logo">
                    <a href="Dashboard.aspx">TeaMart</a>
                </div>
                <ul class="sidebar-nav">
                    <li class="sidebar-item">
                        <a href="Dashboard.aspx" class="sidebar-link active">Dashboard</a>
                    </li>
                    <li class="sidebar-item">
                        <a href="Users.aspx" class="sidebar-link">Users</a>
                    </li>
                    <li class="sidebar-item">
                        <a href="#products" class="sidebar-link" data-toggle="collapse" aria-expanded="false">Products</a>
                        <ul id="products" class="sidebar-dropdown">
                            <li class="sidebar-item">
                                <a href="Tea.aspx" class="sidebar-link">Tea</a>
                            </li>
                            <li class="sidebar-item">
                                <a href="Coffee.aspx" class="sidebar-link">Coffee</a>
                            </li>
                        </ul>
                    </li>
                    <li class="sidebar-item">
                        <a href="Contacts.aspx" class="sidebar-link">Contacts</a>
                    </li>
                    <li class="sidebar-item">
                        <a href="Orders.aspx" class="sidebar-link">Orders</a>
                    </li>
                    <li class="sidebar-item">
                        <a href="Reviews.aspx" class="sidebar-link">Reviews</a>
                    </li>
                    <li class="sidebar-item">
                        <a href="Offers.aspx" class="sidebar-link">Offers</a>
                    </li>
                </ul>
            </aside>

            <div class="mobile-overlay" id="mobile-overlay"></div>

            <!-- Main Panel -->
            <div class="main">
                <!-- Top Navigation -->
                <nav class="topbar">
                    <button class="sidebar-toggle" id="sidebar-toggle" type="button" aria-label="Toggle sidebar">
                        <span class="hamburger"></span>
                    </button>
                    <div class="topbar-spacer"></div>
                    <div class="profile-wrap">
                        <button class="profile-button" id="profile-toggle" type="button" aria-expanded="false">
                            <img src='<%= ResolveUrl("~/images/Profile.png") %>' onerror="this.src='https://ui-avatars.com/api/?name=Admin&background=0D8ABC&color=fff'" class="avatar" alt="Profile" />
                        </button>
                        <div class="dropdown-menu" id="profile-menu">
                            <a href="Profile.aspx" class="dropdown-item">Profile</a>
                            <a href="Login.aspx" class="dropdown-item">Logout</a>
                        </div>
                    </div>
                </nav>

                <!-- Floating Theme Switcher -->
                <button type="button" class="theme-toggle" id="theme-toggle" aria-label="Switch theme">
                    <span class="theme-icon" id="theme-icon">&#9788;</span>
                </button>

                <!-- Dashboard Page Content -->
                <main class="page-content">
                    <h1 class="page-header-title">Admin Dashboard</h1>

                    <!-- Widgets Row -->
                    <div class="stats-grid">
                        <!-- Welcome Banner -->
                        <div class="welcome-card">
                            <h2>Welcome to our<br />
                                TeaMart, Admin</h2>
                            <p>Admin Dashboard</p>
                        </div>

                        <!-- Earnings -->
                        <div class="stat-card">
                            <div class="amount">&#8377; 1278.00</div>
                            <div class="label">Total Earnings</div>
                            <div class="trend">&#9650; 5.8% Since Last Month</div>
                        </div>
                    </div>

                    <!-- Admin Users Table -->
                    <div class="table-card">
                        <h3 class="table-card-title">Admin Users</h3>
                        <p class="table-card-subtitle">This all are over Admin Users</p>

                        <div class="table-responsive">
                            <table class="custom-table">
                                <thead>
                                    <tr>
                                        <th style="width: 8%;">Id</th>
                                        <th style="width: 25%;">Username</th>
                                        <th style="width: 43%;">Email</th>
                                        <th style="width: 12%;">Update</th>
                                        <th style="width: 12%;">Delete</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td>1</td>
                                        <td>shreyu</td>
                                        <td>shreyughodasara78@gmail.com</td>
                                        <td>
                                            <a href="UpdateUser.aspx?id=1" class="btn-action btn-update">Update</a>
                                        </td>
                                        <td>
                                            <a href="DeleteUser.aspx?id=1" class="btn-action btn-delete" onclick="return confirm('Are you sure you want to delete this user?');">Delete</a>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>2</td>
                                        <td>sujal</td>
                                        <td>sujalpatel8017@gmail.com</td>
                                        <td>
                                            <a href="UpdateUser.aspx?id=2" class="btn-action btn-update">Update</a>
                                        </td>
                                        <td>
                                            <a href="DeleteUser.aspx?id=2" class="btn-action btn-delete" onclick="return confirm('Are you sure you want to delete this user?');">Delete</a>
                                        </td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </main>
            </div>
        </div>
    </form>

    <script>
(function () {
    var sidebar = document.getElementById("sidebar");
    var sidebarToggle = document.getElementById("sidebar-toggle");
    var overlay = document.getElementById("mobile-overlay");
    var profileToggle = document.getElementById("profile-toggle");
    var profileMenu = document.getElementById("profile-menu");
    var themeToggle = document.getElementById("theme-toggle");
    var themeIcon = document.getElementById("theme-icon");

    function isMobile() {
        return window.matchMedia("(max-width: 767.98px)").matches;
    }

    function toggleSidebar() {
        sidebar.classList.toggle("collapsed");
        if (isMobile()) {
            document.body.classList.toggle("sidebar-open", sidebar.classList.contains("collapsed"));
        }
    }

    sidebarToggle.addEventListener("click", toggleSidebar);
    overlay.addEventListener("click", function () {
        sidebar.classList.remove("collapsed");
        document.body.classList.remove("sidebar-open");
    });

    // Submenu toggle for Products
    document.querySelectorAll('[data-toggle="collapse"]').forEach(function (link) {
        link.addEventListener("click", function (event) {
            event.preventDefault();
            var target = document.getElementById("products");
            var opened = target.classList.toggle("show");
            link.classList.toggle("expanded", opened);
            link.setAttribute("aria-expanded", opened ? "true" : "false");
        });
    });

    // Profile menu dropdown
    profileToggle.addEventListener("click", function (event) {
        event.preventDefault();
        var opened = profileMenu.classList.toggle("show");
        profileToggle.setAttribute("aria-expanded", opened ? "true" : "false");
    });

    document.addEventListener("click", function (event) {
        if (!event.target.closest(".profile-wrap")) {
            profileMenu.classList.remove("show");
            profileToggle.setAttribute("aria-expanded", "false");
        }
    });

    // Theme Switcher (Dark / Light)
    function setTheme(theme) {
        document.documentElement.setAttribute("data-bs-theme", theme);
        themeIcon.textContent = theme === "dark" ? "☀" : "☾";
        try { localStorage.setItem("teaMartAdminTheme", theme); } catch (e) { }
    }

    themeToggle.addEventListener("click", function () {
        var current = document.documentElement.getAttribute("data-bs-theme") || "light";
        setTheme(current === "dark" ? "light" : "dark");
    });

    try {
        var savedTheme = localStorage.getItem("teaMartAdminTheme") || "light";
        document.documentElement.setAttribute("data-bs-theme", savedTheme);
        themeIcon.textContent = savedTheme === "dark" ? "☀" : "☾";
    } catch (e) { }

    window.addEventListener("resize", function () {
        if (!isMobile()) {
            document.body.classList.remove("sidebar-open");
            sidebar.classList.remove("collapsed");
        }
    });
})();
</script>
</body>
</html>