<%@ Page Title="Exclusive Offers - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" %>
<%@ Import Namespace="System.Configuration" %>
<%@ Import Namespace="System.Data" %>
<%@ Import Namespace="System.Data.SqlClient" %>

<script runat="server">
    string connStr = ConfigurationManager.ConnectionStrings["TeaMartDB"].ConnectionString;

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadUserOffers();
        }
    }

    private void LoadUserOffers()
    {
        using (SqlConnection con = new SqlConnection(connStr))
        {
            // Active offers (ValidTo null hoy athva aaje/pachhi ni date hoy) show karva mate
            string query = @"SELECT * FROM dbo.Offers 
                             WHERE ValidTo IS NULL OR ValidTo >= CAST(GETDATE() AS DATE)
                             ORDER BY Id DESC";

            using (SqlCommand cmd = new SqlCommand(query, con))
            {
                using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    sda.Fill(dt);

                    if (dt.Rows.Count > 0)
                    {
                        rptUserOffers.DataSource = dt;
                        rptUserOffers.DataBind();
                        pnlNoOffers.Visible = false;
                    }
                    else
                    {
                        rptUserOffers.DataSource = null;
                        rptUserOffers.DataBind();
                        pnlNoOffers.Visible = true;
                    }
                }
            }
        }
    }

    protected string GetRedirectLink(object redirectUrlObj)
    {
        if (redirectUrlObj == null || redirectUrlObj == DBNull.Value || string.IsNullOrWhiteSpace(redirectUrlObj.ToString()))
        {
            return ResolveUrl("~/User/Tea.aspx");
        }

        string url = redirectUrlObj.ToString().Trim();

        // Jo database ma ~/FirstUser/Tea.aspx save hoy to User folder mate ~/User/Tea.aspx banavi dese
        if (url.StartsWith("~/FirstUser/", StringComparison.OrdinalIgnoreCase))
        {
            url = "~/User/" + url.Substring(12);
        }

        return ResolveUrl(url);
    }
</script>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .offer-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .offers-container {
            max-width: 1260px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Top Large Orange Hero Banner */
        .exclusive-hero-banner {
            background-color: #f26544;
            color: #ffffff;
            border-radius: 18px;
            padding: 60px 25px;
            text-align: center;
            box-shadow: 0 10px 30px rgba(242, 101, 68, 0.22);
            margin-bottom: 45px;
        }

        .exclusive-hero-banner h1 {
            font-size: 38px;
            font-weight: 900;
            letter-spacing: 1.5px;
            margin: 0 0 12px 0;
            text-transform: uppercase;
        }

        .exclusive-hero-banner p {
            font-size: 13.5px;
            color: #ffeae5;
            margin: 0;
            font-weight: 400;
        }

        /* 4 Cards Grid Layout */
        .figma-cards-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 22px;
        }

        /* Dark Navy Cards */
        .dark-offer-card {
            background-color: #1f2732;
            border-radius: 14px;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            box-shadow: 0 6px 20px rgba(0, 0, 0, 0.12);
            transition: transform 0.25s ease, box-shadow 0.25s ease;
        }

        .dark-offer-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 28px rgba(0, 0, 0, 0.22);
        }

        /* Top Thumbnail Area */
        .offer-card-thumb {
            position: relative;
            height: 195px;
            width: 100%;
            background-color: #2c3644;
            overflow: hidden;
        }

        .offer-card-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        /* Discount Circle Badge */
        .badge-circle-green {
            position: absolute;
            top: 12px;
            right: 12px;
            background-color: #27ae60;
            color: #ffffff;
            width: 48px;
            height: 48px;
            border-radius: 50%;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            font-size: 9px;
            font-weight: 800;
            line-height: 1.1;
            text-align: center;
            box-shadow: 0 3px 8px rgba(0, 0, 0, 0.25);
            padding: 2px;
        }

        /* Validity Strip */
        .badge-strip-red {
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            background-color: #d93829;
            color: #ffffff;
            font-size: 10px;
            font-weight: 800;
            text-align: center;
            padding: 5px 0;
            letter-spacing: 0.8px;
            text-transform: uppercase;
        }

        /* Card Content */
        .dark-card-body {
            padding: 22px 18px 24px 18px;
            text-align: center;
            display: flex;
            flex-direction: column;
            flex-grow: 1;
        }

        .offer-headline {
            font-size: 12.5px;
            font-weight: 800;
            color: #ffffff;
            letter-spacing: 0.5px;
            line-height: 1.45;
            min-height: 38px;
            margin: 0 0 12px 0;
            text-transform: uppercase;
        }

        .offer-subtext {
            font-size: 11px;
            color: #8fa0ad;
            line-height: 1.55;
            min-height: 44px;
            margin: 0 0 22px 0;
        }

        /* Green Button */
        .btn-shop-green {
            background-color: #27ae60;
            color: #ffffff !important;
            font-size: 12px;
            font-weight: 800;
            padding: 10px 0;
            border-radius: 7px;
            text-decoration: none;
            display: block;
            width: 100%;
            margin-top: auto;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: none;
            cursor: pointer;
            transition: background-color 0.2s ease;
        }

        .btn-shop-green:hover {
            background-color: #219653;
        }

        .no-offers-box {
            grid-column: 1 / -1;
            text-align: center;
            padding: 40px 20px;
            background: #ffffff;
            border-radius: 12px;
            color: #64748b;
            font-size: 15px;
            font-weight: 600;
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .figma-cards-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 600px) {
            .figma-cards-grid {
                grid-template-columns: 1fr;
            }
            .exclusive-hero-banner {
                padding: 40px 18px;
            }
            .exclusive-hero-banner h1 {
                font-size: 28px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="offer-page-bg">
        <div class="offers-container">

            <!-- Hero Banner -->
            <div class="exclusive-hero-banner">
                <h1>Exclusive Offers</h1>
                <p>Grab amazing deals on your favorite products before they're gone!</p>
            </div>

            <!-- Dynamic Offers Grid -->
            <div class="figma-cards-grid">

                <asp:Repeater ID="rptUserOffers" runat="server">
                    <ItemTemplate>
                        <div class="dark-offer-card">
                            <div class="offer-card-thumb">
                                <img src='<%# Eval("ImageUrl") != DBNull.Value && !string.IsNullOrEmpty(Eval("ImageUrl").ToString()) ? ResolveUrl(Eval("ImageUrl").ToString()) : ResolveUrl("~/images/T1.jpg") %>' 
                                     alt='<%# Eval("Title") %>' 
                                     onerror="this.src='/images/T1.jpg';" />

                                <%# Eval("Discount") != DBNull.Value && !string.IsNullOrEmpty(Eval("Discount").ToString()) 
                                    ? "<div class='badge-circle-green'>" + Eval("Discount").ToString() + "<br />OFF</div>" 
                                    : "" %>

                                <%# Eval("ValidTo") != DBNull.Value 
                                    ? "<div class='badge-strip-red'>Valid Till: " + Convert.ToDateTime(Eval("ValidTo")).ToString("dd MMM yyyy") + "</div>" 
                                    : "" %>
                            </div>

                            <div class="dark-card-body">
                                <h3 class="offer-headline"><%# Eval("Title") %></h3>
                                <p class="offer-subtext"><%# Eval("Description") %></p>
                                <a href='<%# GetRedirectLink(Eval("RedirectUrl")) %>' class="btn-shop-green">
                                    <%# Eval("ButtonText") != DBNull.Value && !string.IsNullOrEmpty(Eval("ButtonText").ToString()) ? Eval("ButtonText").ToString() : "SHOP NOW" %>
                                </a>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <asp:Panel ID="pnlNoOffers" runat="server" Visible="false" CssClass="no-offers-box">
                    No active offers available right now. Check back soon!
                </asp:Panel>

            </div>

        </div>
    </div>
</asp:Content>