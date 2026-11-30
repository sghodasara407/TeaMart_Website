<%@ Page Title="Coffee Collection - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" CodeFile="Coffee.aspx.cs" Inherits="TeaMart.User.Coffee" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .coffee-page-wrapper {
            background-color: #fcfcfc;
            min-height: 100vh;
            padding: 50px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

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

        .status-banner {
            display: block;
            max-width: 1160px;
            margin: 0 auto 24px auto;
            padding: 13px 18px;
            border-radius: 8px;
            font-size: 13.5px;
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

        .cards-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 28px;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 20px;
        }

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

        .offer-badge {
            position: absolute;
            top: 14px;
            left: 14px;
            background-color: #dc2626;
            color: #ffffff;
            font-size: 11px;
            font-weight: 700;
            padding: 3px 10px;
            border-radius: 6px;
            letter-spacing: 0.3px;
            box-shadow: 0 2px 6px rgba(220, 38, 38, 0.28);
        }

        .coffee-card-content {
            padding: 22px 22px 20px 22px;
            display: flex;
            flex-direction: column;
            flex: 1;
        }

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

        .coffee-item-title {
            font-size: 16px;
            font-weight: 700;
            color: #1e293b;
            margin: 0 0 6px 0;
        }

        .product-rating-row {
            display: flex;
            align-items: center;
            gap: 6px;
            margin: 0 0 10px 0;
        }

        .rating-stars {
            font-size: 14px;
            line-height: 1;
            letter-spacing: 1px;
        }

        .rating-text {
            font-size: 12px;
            font-weight: 600;
            color: #475569;
        }

        .coffee-item-desc {
            font-size: 12px;
            color: #64748b;
            line-height: 1.5;
            margin: 0 0 20px 0;
            min-height: 36px;
        }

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
            color: #475569;
            font-size: 15px;
            font-weight: 700;
            width: 28px;
            height: 100%;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background 0.15s, color 0.15s;
            padding: 0;
            user-select: none;
        }

            .stepper-btn:hover {
                background-color: #f1f5f9;
                color: #0f172a;
            }

        .stepper-input {
            width: 30px;
            text-align: center;
            border: none;
            font-size: 13px;
            font-weight: 700;
            color: #1e293b;
            outline: none;
            background: transparent;
            padding: 0;
        }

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

            .btn-cart-add.disabled-btn {
                background-color: #94a3b8;
                pointer-events: none;
                cursor: not-allowed;
            }

            .btn-cart-add i {
                font-size: 11.5px;
            }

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

        <div class="collection-header">
            <h1>Coffee Collection</h1>
            <p>Artisanal blends for the perfect morning ritual.</p>
        </div>

        <asp:Label ID="lblCartAlert" runat="server" Visible="false" EnableViewState="false" />

        <div class="cards-grid">

            <asp:Repeater ID="rptCoffee" runat="server" OnItemCommand="rptCoffee_ItemCommand">
                <ItemTemplate>
                    <div class="coffee-card">
                        <div class="coffee-img-wrap">
                            <img src='<%# GetImageUrl(Eval("ImageUrl")) %>'
                                alt='<%#: Eval("Name") %>'
                                onerror="this.onerror=null;this.src='/images/C1.jpg';" />

                            <asp:PlaceHolder runat="server" Visible='<%# HasDiscount(Eval("Price"), Eval("New_Price")) %>'>
                                <span class="offer-badge"><%# GetDiscountPercent(Eval("Price"), Eval("New_Price")) %>% OFF</span>
                            </asp:PlaceHolder>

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

                            <div class="product-rating-row">
                                <span class="rating-stars"><%# GetRatingStarsHtml(Eval("AvgRating")) %></span>
                                <span class="rating-text"><%# GetRatingText(Eval("AvgRating"), Eval("TotalReviews")) %></span>
                            </div>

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
                                        <button type="button" class="stepper-btn" onclick="changeCoffeeQty('<%# Container.ItemIndex %>', -1, <%# GetMaxQty(Eval("Quantity")) %>)">-</button>
                                        <asp:TextBox ID="txtQty" runat="server" Text="1" CssClass="stepper-input" />
                                        <button type="button" class="stepper-btn" onclick="changeCoffeeQty('<%# Container.ItemIndex %>', 1, <%# GetMaxQty(Eval("Quantity")) %>)">+</button>
                                    </div>

                                    <asp:LinkButton ID="btnAddToCart"
                                        runat="server"
                                        CommandName="AddToCart"
                                        CommandArgument='<%# Eval("Id") %>'
                                        Enabled='<%# IsInStock(Eval("Quantity")) %>'
                                        CssClass='<%# IsInStock(Eval("Quantity")) ? "btn-cart-add" : "btn-cart-add disabled-btn" %>'>
                                        <i class="fa-solid fa-basket-shopping"></i> Add
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:PlaceHolder ID="phNoData" runat="server" Visible="false">
                <div class="empty-state">
                    <asp:Label ID="lblStatus" runat="server" Text="No coffee products available right now." />
                </div>
            </asp:PlaceHolder>

        </div>

    </div>

    <script type="text/javascript">
function changeCoffeeQty(index, delta, stockQty) {
    var inputs = document.querySelectorAll(".coffee-card .stepper-input");
    var qtyInput = inputs[parseInt(index, 10)];
    if (!qtyInput) return;

    var currentQty = parseInt(qtyInput.value, 10);
    if (isNaN(currentQty) || currentQty < 1) {
        currentQty = 1;
    }

    var maxLimit = (typeof stockQty === "number" && stockQty > 1) ? stockQty : 99;
    var newQty = currentQty + delta;

    if (newQty < 1) newQty = 1;
    if (newQty > maxLimit) newQty = maxLimit;

    qtyInput.value = newQty;
}
</script>
</asp:Content>