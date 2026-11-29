<%@ Page Title="Cart - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" CodeFile="Cart.aspx.cs" Inherits="TeaMart.User.Cart" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .cart-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .cart-wrapper {
            max-width: 900px;
            margin: 0 auto;
            padding: 0 20px;
        }

        .cart-header {
            text-align: center;
            margin-bottom: 35px;
        }

        .cart-header h1 {
            font-size: 32px;
            font-weight: 800;
            color: #174226;
            margin: 0 0 8px 0;
            letter-spacing: -0.3px;
        }

        .cart-header p {
            font-size: 13.5px;
            color: #64748b;
            margin: 0;
        }

        .status-banner {
            display: block;
            margin-bottom: 18px;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
        }

        .status-success {
            background-color: #d1fae5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }

        .status-error {
            background-color: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .cart-card {
            background-color: #ffffff;
            border-radius: 16px;
            border: 1px solid #f1f0ea;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.04);
            padding: 28px 32px;
        }

        .cart-list {
            display: flex;
            flex-direction: column;
        }

        .cart-item-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 20px 0;
            border-bottom: 1px solid #f1f3f5;
            gap: 20px;
        }

        .cart-item-row:first-child {
            padding-top: 5px;
        }

        .item-details-wrap {
            display: flex;
            align-items: center;
            gap: 18px;
        }

        .cart-item-img {
            width: 82px;
            height: 82px;
            border-radius: 10px;
            object-fit: cover;
            border: 1px solid #f1f3f5;
            background-color: #f8fafc;
        }

        .cart-item-title {
            font-size: 15.5px;
            font-weight: 700;
            color: #1e293b;
            margin-bottom: 4px;
        }

        .cart-item-meta {
            font-size: 12px;
            color: #64748b;
            margin-bottom: 5px;
        }

        .cart-item-price {
            font-size: 15.5px;
            font-weight: 800;
            color: #174226;
        }

        .item-actions-wrap {
            display: flex;
            align-items: center;
            gap: 14px;
        }

        .stepper-box {
            display: flex;
            align-items: center;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            background-color: #ffffff;
            overflow: hidden;
            height: 34px;
        }

        .stepper-btn {
            background: transparent;
            border: none;
            color: #475569;
            font-size: 15px;
            font-weight: 700;
            width: 30px;
            height: 100%;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            transition: background-color 0.15s;
        }

        .stepper-btn:hover {
            background-color: #f1f5f9;
            color: #0f172a;
        }

        .stepper-val {
            width: 34px;
            text-align: center;
            font-size: 13.5px;
            font-weight: 700;
            color: #1e293b;
            user-select: none;
        }

        .btn-remove-item {
            background-color: #fef2f2;
            color: #ef4444 !important;
            border: 1px solid #fecaca;
            width: 34px;
            height: 34px;
            border-radius: 6px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .btn-remove-item:hover {
            background-color: #fee2e2;
            color: #dc2626 !important;
            border-color: #fca5a5;
        }

        .btn-remove-item svg {
            width: 16px;
            height: 16px;
            display: block;
        }

        .empty-cart-box {
            text-align: center;
            padding: 45px 20px;
        }

        .empty-cart-box p {
            font-size: 15px;
            color: #64748b;
            margin: 0 0 18px 0;
        }

        .btn-shop-now {
            display: inline-block;
            background-color: #143823;
            color: #ffffff !important;
            padding: 10px 22px;
            border-radius: 8px;
            font-size: 13.5px;
            font-weight: 600;
            text-decoration: none;
            margin: 0 6px;
        }

        .cart-footer-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 25px;
            padding-top: 15px;
            border-top: 1px solid #edf0f2;
            flex-wrap: wrap;
            gap: 16px;
        }

        .cart-total-label {
            font-size: 13.5px;
            color: #64748b;
            margin-bottom: 2px;
        }

        .cart-total-val {
            font-size: 22px;
            font-weight: 800;
            color: #0f172a;
        }

        .btn-checkout {
            background-color: #143823;
            color: #ffffff !important;
            font-size: 13.5px;
            font-weight: 700;
            padding: 12px 28px;
            border-radius: 8px;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: background-color 0.2s ease, transform 0.1s ease;
        }

        .btn-checkout:hover {
            background-color: #0d2617;
            transform: translateY(-1px);
        }

        @media (max-width: 600px) {
            .cart-card {
                padding: 20px 18px;
            }

            .cart-item-row {
                flex-direction: column;
                align-items: flex-start;
            }

            .item-actions-wrap {
                width: 100%;
                justify-content: space-between;
                margin-top: 10px;
            }

            .cart-footer-row {
                flex-direction: column;
                align-items: flex-start;
            }

            .btn-checkout {
                width: 100%;
                justify-content: center;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="cart-page-bg">
        <div class="cart-wrapper">
            
            <div class="cart-header">
                <h1>Shopping Cart</h1>
                <p>Review your selected items before proceeding to payment.</p>
            </div>

            <asp:Label ID="lblCartMsg" runat="server" Visible="false" EnableViewState="false" />

            <div class="cart-card">

                <asp:Panel ID="pnlCartItems" runat="server">
                    <div class="cart-list">
                        <asp:Repeater ID="rptCart" runat="server" OnItemCommand="rptCart_ItemCommand">
                            <ItemTemplate>
                                <div class="cart-item-row">
                                    <div class="item-details-wrap">
                                        <img src='<%# GetImageUrl(Eval("ImageUrl")) %>'
                                             class="cart-item-img"
                                             alt='<%#: Eval("ProductName") %>'
                                             onerror="this.onerror=null;this.src='/images/T1.jpg';" />
                                        <div>
                                            <div class="cart-item-title"><%#: Eval("ProductName") %></div>
                                            <div class="cart-item-meta">
                                                Unit Price: &#8377;<%# FormatAmount(Eval("Price")) %> &bull; Added: <%# FormatDate(Eval("Created_at")) %>
                                            </div>
                                            <div class="cart-item-price">&#8377;<%# FormatAmount(Eval("TotalPrice")) %></div>
                                        </div>
                                    </div>

                                    <div class="item-actions-wrap">
                                        <div class="stepper-box">
                                            <asp:LinkButton ID="btnDecrease"
                                                runat="server"
                                                CommandName="DecreaseQty"
                                                CommandArgument='<%# Eval("CartId") %>'
                                                CssClass="stepper-btn">-</asp:LinkButton>

                                            <span class="stepper-val"><%# Eval("Quantity") %></span>

                                            <asp:LinkButton ID="btnIncrease"
                                                runat="server"
                                                CommandName="IncreaseQty"
                                                CommandArgument='<%# Eval("CartId") %>'
                                                CssClass="stepper-btn">+</asp:LinkButton>
                                        </div>

                                        <asp:LinkButton ID="btnRemove"
                                            runat="server"
                                            CommandName="RemoveItem"
                                            CommandArgument='<%# Eval("CartId") %>'
                                            CssClass="btn-remove-item"
                                            ToolTip="Remove Item"
                                            OnClientClick="return confirm('Remove this item from your cart?');">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                                <polyline points="3 6 5 6 21 6"></polyline>
                                                <path d="M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6"></path>
                                                <path d="M10 11v6"></path>
                                                <path d="M14 11v6"></path>
                                                <path d="M9 6V4a1 1 0 0 1 1-1h4a1 1 0 0 1 1 1v2"></path>
                                            </svg>
                                        </asp:LinkButton>
                                    </div>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>

                    <div class="cart-footer-row">
                        <div>
                            <div class="cart-total-label">Subtotal (<asp:Literal ID="litItemCount" runat="server" Text="0" /> items)</div>
                            <div class="cart-total-val">&#8377;<asp:Literal ID="litSubtotal" runat="server" Text="0.00" /></div>
                        </div>
                        <a href="Payment.aspx" class="btn-checkout">
                            Proceed to Checkout
                            <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                                <line x1="5" y1="12" x2="19" y2="12"></line>
                                <polyline points="12 5 19 12 12 19"></polyline>
                            </svg>
                        </a>
                    </div>
                </asp:Panel>

                <asp:Panel ID="pnlEmptyCart" runat="server" Visible="false" CssClass="empty-cart-box">
                    <p>Your shopping cart is empty.</p>
                    <a href="Tea.aspx" class="btn-shop-now">Explore Tea</a>
                    <a href="Coffee.aspx" class="btn-shop-now">Explore Coffee</a>
                </asp:Panel>

            </div>

        </div>
    </div>
</asp:Content>