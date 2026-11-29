<%@ Page Title="Coffee Collection - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeFile="Coffee.aspx.cs" Inherits="TeaMart.FirstUser.Coffee" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">

    <style>
        .coffee-page-wrapper {
            background-color: #fcfcfc;
            min-height: 100vh;
            padding: 50px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        /* Top Header */
        .collection-header {
            text-align: center;
            margin-bottom: 40px;
        }

            .collection-header h1 {
                font-size: 32px;
                font-weight: 800;
                color: #174226;
                margin: 0 0 8px 0;
                letter-spacing: -0.3px;
            }

            .collection-header p {
                font-size: 13px;
                color: #64748b;
                margin: 0;
                font-weight: 400;
            }

        /* 3-Column Grid Container */
        .cards-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 28px;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Product Card */
        .coffee-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1px solid #eef0f2;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.03);
            display: flex;
            flex-direction: column;
            transition: transform 0.25s ease, box-shadow 0.25s ease;
        }

            .coffee-card:hover {
                transform: translateY(-4px);
                box-shadow: 0 10px 22px rgba(0, 0, 0, 0.07);
            }

        /* Image Box */
        .coffee-img-wrap {
            position: relative;
            width: 100%;
            height: 230px;
            background-color: #f1f3f5;
            overflow: hidden;
        }

            .coffee-img-wrap img {
                width: 100%;
                height: 100%;
                object-fit: cover;
                display: block;
            }

        /* Top-Right Badge */
        .card-badge {
            position: absolute;
            top: 14px;
            right: 14px;
            background-color: #10b981;
            color: #ffffff;
            font-size: 11px;
            font-weight: 700;
            padding: 3px 12px;
            border-radius: 6px;
            text-transform: capitalize;
            box-shadow: 0 2px 6px rgba(16, 185, 129, 0.25);
        }

        .badge-out {
            background-color: #ef4444;
            box-shadow: 0 2px 6px rgba(239, 68, 68, 0.25);
        }

        /* Card Content Body */
        .coffee-card-content {
            padding: 22px 22px 20px 22px;
            display: flex;
            flex-direction: column;
            flex: 1;
        }

        /* Tags Row */
        .tags-list {
            display: flex;
            gap: 6px;
            margin-bottom: 12px;
            flex-wrap: wrap;
        }

        .tag-pill {
            background-color: #ecfdf5;
            color: #10b981;
            font-size: 10.5px;
            font-weight: 600;
            padding: 2.5px 8px;
            border-radius: 4px;
        }

        /* Title & Description */
        .coffee-item-title {
            font-size: 16px;
            font-weight: 700;
            color: #1e293b;
            margin: 0 0 8px 0;
        }

        .coffee-item-desc {
            font-size: 12px;
            color: #64748b;
            line-height: 1.5;
            margin: 0 0 20px 0;
            min-height: 36px;
        }

        /* Bottom Action Bar */
        .coffee-footer-row {
            margin-top: auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .price-wrap {
            display: flex;
            flex-direction: column;
        }

        .item-price {
            font-size: 18px;
            font-weight: 800;
            color: #0f172a;
        }

        .old-price {
            font-size: 12px;
            color: #94a3b8;
            text-decoration: line-through;
        }

        .controls-group {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        /* Quantity Box */
        .stepper-box {
            display: flex;
            align-items: center;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            background-color: #ffffff;
            overflow: hidden;
            height: 32px;
        }

        .stepper-btn {
            background: transparent;
            border: none;
            color: #94a3b8;
            font-size: 13px;
            font-weight: 600;
            width: 26px;
            height: 100%;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background 0.15s, color 0.15s;
            padding: 0;
        }

            .stepper-btn:hover {
                background-color: #f1f5f9;
                color: #334155;
            }

        .stepper-input {
            width: 28px;
            text-align: center;
            border: none;
            font-size: 12.5px;
            font-weight: 700;
            color: #1e293b;
            outline: none;
            background: transparent;
            padding: 0;
        }

        /* Add to Cart Button */
        .btn-cart-add {
            background-color: #143823;
            color: #ffffff !important;
            border: none;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            height: 32px;
            padding: 0 14px;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            cursor: pointer;
            transition: background-color 0.2s ease;
            text-decoration: none;
        }

            .btn-cart-add:hover {
                background-color: #0d2617;
            }

            .btn-cart-add:disabled {
                background-color: #94a3b8;
                cursor: not-allowed;
            }

            .btn-cart-add i {
                font-size: 11.5px;
            }

        /* Empty & Status Messages */
        .empty-state {
            grid-column: 1 / -1;
            text-align: center;
            padding: 40px 20px;
            background: #fff;
            border-radius: 12px;
            border: 1px solid #eef0f2;
            color: #64748b;
            font-size: 15px;
        }

        #coffeeMessage {
            display: none;
            max-width: 1200px;
            margin: 25px auto 0;
            padding: 14px 20px;
            border-radius: 8px;
            background-color: #d1fae5;
            color: #065f46;
            border: 1px solid #a7f3d0;
            font-size: 13.5px;
            font-weight: 600;
        }

        /* Responsive Layout */
        @media (max-width: 992px) {
            .cards-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 640px) {
            .cards-grid {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .coffee-img-wrap {
                height: 210px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="coffee-page-wrapper">

        <!-- Header -->
        <div class="collection-header">
            <h1>Coffee Collection</h1>
            <p>Artisanal blends for the perfect morning ritual.</p>
        </div>

        <!-- Dynamic Cards Grid -->
        <div class="cards-grid">

            <asp:Repeater ID="rptCoffeeCollection" runat="server">
                <ItemTemplate>
                    <div class="coffee-card">
                        <div class="coffee-img-wrap">
                            <img src='<%# GetImageUrl(Eval("ImageUrl")) %>'
                                 alt='<%#: Eval("Name") %>'
                                 onerror="this.onerror=null;this.src='/images/C1.jpg';" />
                            <span class='<%# IsInStock(Eval("Quantity")) ? "card-badge" : "card-badge badge-out" %>'>
                                <%# IsInStock(Eval("Quantity")) ? "Fresh" : "Out of Stock" %>
                            </span>
                        </div>

                        <div class="coffee-card-content">
                            <div class="tags-list">
                                <asp:Repeater ID="rptTags" runat="server" DataSource='<%# GetTags(Eval("Tag")) %>'>
                                    <ItemTemplate>
                                        <span class="tag-pill"><%#: Container.DataItem %></span>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </div>

                            <h3 class="coffee-item-title"><%#: Eval("Name") %></h3>
                            <p class="coffee-item-desc"><%#: Eval("Description") %></p>

                            <div class="coffee-footer-row">
                                <div class="price-wrap">
                                    <span class="item-price">&#8377;<%# GetDisplayPrice(Eval("Price"), Eval("New_Price")) %></span>
                                    <asp:PlaceHolder runat="server" Visible='<%# HasDiscount(Eval("Price"), Eval("New_Price")) %>'>
                                        <span class="old-price">&#8377;<%# FormatAmount(Eval("Price")) %></span>
                                    </asp:PlaceHolder>
                                </div>

                                <div class="controls-group">
                                    <div class="stepper-box">
                                        <button type="button" class="stepper-btn" onclick="decreaseQty('c_qty_<%# Eval("Id") %>')">-</button>
                                        <input type="text" id='c_qty_<%# Eval("Id") %>' class="stepper-input" value="1" readonly />
                                        <button type="button" class="stepper-btn" onclick="increaseQty('c_qty_<%# Eval("Id") %>', <%# GetMaxQty(Eval("Quantity")) %>)">+</button>
                                    </div>
                                    <button type="button"
                                            class="btn-cart-add"
                                            <%# IsInStock(Eval("Quantity")) ? "" : "disabled='disabled'" %>
                                            onclick="addToCart('<%# EscapeJs(Eval("Name")) %>', <%# GetDisplayPrice(Eval("Price"), Eval("New_Price")) %>, 'c_qty_<%# Eval("Id") %>')">
                                        <i class="fa-solid fa-basket-shopping"></i>Add
                                    </button>
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:PlaceHolder ID="phNoCoffee" runat="server" Visible="false">
                <div class="empty-state">
                    <asp:Label ID="lblStatus" runat="server" Text="No coffee products available right now." />
                </div>
            </asp:PlaceHolder>

        </div>

        <!-- Add to Cart Message -->
        <div id="coffeeMessage" role="alert"></div>

    </div>

    <!-- Stepper & Add to Cart JavaScript -->
    <script type="text/javascript">
function increaseQty(qtyId, maxQty) {
    var qtyElement = document.getElementById(qtyId);
    if (!qtyElement) return;

    var limit = maxQty > 0 ? maxQty : 99;
    var qty = parseInt(qtyElement.value, 10) || 1;
    if (qty < limit) {
        qtyElement.value = qty + 1;
    }
}

function decreaseQty(qtyId) {
    var qtyElement = document.getElementById(qtyId);
    if (!qtyElement) return;

    var qty = parseInt(qtyElement.value, 10) || 1;
    if (qty > 1) {
        qtyElement.value = qty - 1;
    }
}

function addToCart(name, price, qtyId) {
    var qtyElement = document.getElementById(qtyId);
    var messageElement = document.getElementById("coffeeMessage");
    if (!qtyElement || !messageElement) return;

    var quantity = parseInt(qtyElement.value, 10) || 1;
    var total = price * quantity;

    messageElement.textContent = name + " - " + quantity + " pack(s) added. Total: ₹" + total.toFixed(2);
    messageElement.style.display = "block";

    messageElement.scrollIntoView({
        behavior: "smooth",
        block: "nearest"
    });
}
</script>
</asp:Content>