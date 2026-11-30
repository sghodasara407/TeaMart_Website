<%@ Page Title="Search Results - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="Search.aspx.cs" Inherits="TeaMart.FirstUser.Search" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .search-section {
            padding: 45px 0 60px;
            background: #F8FAFC;
            min-height: 60vh;
        }

        .search-header {
            margin-bottom: 30px;
            border-bottom: 2px solid #E2E8F0;
            padding-bottom: 14px;
        }

        .search-header h2 {
            margin: 0;
            font-size: 24px;
            color: #1E293B;
        }

        .search-header span {
            color: #F5B01E;
        }

        .product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
            gap: 24px;
        }

        .product-card {
            background: #FFFFFF;
            border-radius: 10px;
            border: 1px solid #E2E8F0;
            overflow: hidden;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
            display: flex;
            flex-direction: column;
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }

        .product-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.09);
        }

        .product-img-wrap {
            position: relative;
            width: 100%;
            height: 200px;
            background: #F1F5F9;
        }

        .product-img-wrap img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .product-category-badge {
            position: absolute;
            top: 10px;
            left: 10px;
            background: #2B3539;
            color: #F5B01E;
            font-size: 11px;
            font-weight: 700;
            padding: 4px 10px;
            border-radius: 20px;
            text-transform: uppercase;
        }

        .product-tag-badge {
            position: absolute;
            top: 10px;
            right: 10px;
            background: #22C55E;
            color: #FFFFFF;
            font-size: 11px;
            font-weight: 600;
            padding: 4px 9px;
            border-radius: 4px;
        }

        .product-body {
            padding: 18px;
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .product-title {
            margin: 0 0 8px;
            font-size: 17px;
            font-weight: 700;
            color: #1E293B;
        }

        .product-desc {
            font-size: 13px;
            color: #64748B;
            line-height: 1.5;
            margin: 0 0 16px;
            flex: 1;
        }

        .product-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            border-top: 1px solid #F1F5F9;
            padding-top: 12px;
        }

        .price-wrap {
            display: flex;
            align-items: baseline;
            gap: 8px;
        }

        .current-price {
            font-size: 18px;
            font-weight: 700;
            color: #16A34A;
        }

        .old-price {
            font-size: 13px;
            color: #94A3B8;
            text-decoration: line-through;
        }

        .btn-view-cat {
            background: #F5B01E;
            color: #1E293B;
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 700;
            padding: 7px 14px;
            border-radius: 5px;
            transition: background 0.2s ease;
        }

        .btn-view-cat:hover {
            background: #E29E10;
        }

        .not-found-box {
            background: #FFFFFF;
            border: 1px solid #E2E8F0;
            border-radius: 10px;
            padding: 50px 20px;
            text-align: center;
            max-width: 550px;
            margin: 30px auto;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.04);
        }

        .not-found-box h3 {
            margin: 0 0 10px;
            font-size: 22px;
            color: #DC2626;
        }

        .not-found-box p {
            margin: 0 0 20px;
            font-size: 14px;
            color: #64748B;
        }

        .btn-back-home {
            display: inline-block;
            background: #2B3539;
            color: #FFFFFF;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
            padding: 10px 20px;
            border-radius: 5px;
        }

        .btn-back-home:hover {
            background: #1B232E;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <section class="search-section">
        <div class="tm-container">
            <div class="search-header">
                <h2>
                    Search Results for: <span>"<asp:Label ID="lblSearchQuery" runat="server"></asp:Label>"</span>
                </h2>
            </div>

            <!-- Products Grid -->
            <asp:Panel ID="pnlResults" runat="server" Visible="false">
                <div class="product-grid">
                    <asp:Repeater ID="rptSearchResults" runat="server">
                        <ItemTemplate>
                            <div class="product-card">
                                <div class="product-img-wrap">
                                    <img src='<%# ResolveUrl(string.IsNullOrEmpty(Eval("ImageUrl").ToString()) ? "~/Images/TeaMart.png" : Eval("ImageUrl").ToString()) %>'
                                         alt='<%# Eval("Name") %>'
                                         onerror="this.src='/Images/TeaMart.png';" />
                                    <span class="product-category-badge"><%# Eval("Category") %></span>
                                    <asp:PlaceHolder runat="server" Visible='<%# !string.IsNullOrEmpty(Eval("Tag").ToString()) %>'>
                                        <span class="product-tag-badge"><%# Eval("Tag") %></span>
                                    </asp:PlaceHolder>
                                </div>
                                <div class="product-body">
                                    <h3 class="product-title"><%# Eval("Name") %></h3>
                                    <p class="product-desc"><%# Eval("Description") %></p>
                                    <div class="product-footer">
                                        <div class="price-wrap">
                                            <%# GetPriceHtml(Eval("Price"), Eval("New_Price")) %>
                                        </div>
                                        <a href='<%# ResolveUrl("~/FirstUser/" + Eval("Category") + ".aspx") %>' class="btn-view-cat">
                                            View <%# Eval("Category") %>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </asp:Panel>

            <!-- Product Not Found Message -->
            <asp:Panel ID="pnlNotFound" runat="server" Visible="false">
                <div class="not-found-box">
                    <h3>Product not found</h3>
                    <p>
                        Sorry, no product matching <strong>"<asp:Label ID="lblNotFoundQuery" runat="server"></asp:Label>"</strong> was found in our Tea or Coffee collection.
                    </p>
                    <a href='<%= ResolveUrl("~/FirstUser/Home.aspx") %>' class="btn-back-home">Back to Home</a>
                </div>
            </asp:Panel>
        </div>
    </section>
</asp:Content>