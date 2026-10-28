<%@ Page Title="Tea Collection - TeaMart" Language="C#" MasterPageFile="~/FirstUser/Site.Master" AutoEventWireup="true" CodeBehind="Tea.aspx.cs" Inherits="TeaMart.Tea" %>


<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />

    <style>
        .tea-page-wrapper {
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
        .tea-card {
            background: #ffffff;
            border-radius: 14px;
            border: 1px solid #eef0f2;
            overflow: hidden;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.03);
            display: flex;
            flex-direction: column;
            transition: transform 0.25s ease, box-shadow 0.25s ease;
        }

            .tea-card:hover {
                transform: translateY(-4px);
                box-shadow: 0 10px 22px rgba(0, 0, 0, 0.07);
            }

        /* Image Box */
        .tea-img-wrap {
            position: relative;
            width: 100%;
            height: 230px;
            background-color: #f1f3f5;
            overflow: hidden;
        }

            .tea-img-wrap img {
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

        /* Card Content Body */
        .tea-card-content {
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
        .tea-item-title {
            font-size: 16px;
            font-weight: 700;
            color: #1e293b;
            margin: 0 0 8px 0;
        }

        .tea-item-desc {
            font-size: 12px;
            color: #64748b;
            line-height: 1.5;
            margin: 0 0 20px 0;
            min-height: 36px;
        }

        /* Bottom Action Bar */
        .tea-footer-row {
            margin-top: auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .item-price {
            font-size: 18px;
            font-weight: 800;
            color: #0f172a;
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

            .btn-cart-add i {
                font-size: 11.5px;
            }

        /* Message Box */
        #teaMessage {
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

            .tea-img-wrap {
                height: 210px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="tea-page-wrapper">

        <!-- Header -->
        <div class="collection-header">
            <h1>Premium Collection</h1>
            <p>Curated selections for the discerning palate.</p>
        </div>

        <!-- Cards Grid -->
        <div class="cards-grid">

            <!-- Card 1: Assam CTC Black Tea -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T1.jpg") %>' alt="Assam CTC Black Tea" onerror="this.src='/images/T1.jpg';" />
                    <span class="card-badge">Organic</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Robust</span>
                        <span class="tag-pill">Malty</span>
                    </div>
                    <h3 class="tea-item-title">Assam CTC Black Tea</h3>
                    <p class="tea-item-desc">A strong, full-bodied black tea from the Brahmaputra Valley, known for its rich color and aroma.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;24.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty1')">-</button>
                                <input type="text" id="qty1" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty1')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Assam CTC Black Tea', 24, 'qty1')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card 2: Darjeeling First Flush -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T2.jpg") %>' alt="Darjeeling First Flush" onerror="this.src='/images/T2.jpg';" />
                    <span class="card-badge">Fresh</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Floral</span>
                        <span class="tag-pill">Delicate</span>
                    </div>
                    <h3 class="tea-item-title">Darjeeling First Flush</h3>
                    <p class="tea-item-desc">The 'Champagne of Teas'. This early spring harvest offers delicate floral notes and a light amber liquor.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;28.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty2')">-</button>
                                <input type="text" id="qty2" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty2')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Darjeeling First Flush', 28, 'qty2')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card 3: Authentic Masala Chai -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T3.jpg") %>' alt="Authentic Masala Chai" onerror="this.src='/images/T3.jpg';" />
                    <span class="card-badge">Spiced</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Spicy</span>
                        <span class="tag-pill">Aromatic</span>
                    </div>
                    <h3 class="tea-item-title">Authentic Masala Chai</h3>
                    <p class="tea-item-desc">A fragrant blend of premium Assam black tea infused with hand-crushed green cardamom and spices.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;18.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty3')">-</button>
                                <input type="text" id="qty3" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty3')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Authentic Masala Chai', 18, 'qty3')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card 4: Kashmiri Kahwa -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T4.jpg") %>' alt="Kashmiri Kahwa" onerror="this.src='/images/T4.jpg';" />
                    <span class="card-badge">Premium</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Fragrant</span>
                        <span class="tag-pill">Green</span>
                    </div>
                    <h3 class="tea-item-title">Kashmiri Kahwa</h3>
                    <p class="tea-item-desc">A fragrant Himalayan green tea blend with saffron, almonds, cinnamon, and whole green cardamom.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;32.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty4')">-</button>
                                <input type="text" id="qty4" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty4')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Kashmiri Kahwa', 32, 'qty4')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card 5: Nilgiri Black Tea -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T1.jpg") %>' alt="Nilgiri Black Tea" onerror="this.src='/images/T1.jpg';" />
                    <span class="card-badge">Brisk</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Classic</span>
                        <span class="tag-pill">Black</span>
                    </div>
                    <h3 class="tea-item-title">Nilgiri Black Tea</h3>
                    <p class="tea-item-desc">Exquisite, brisk black tea from the Blue Mountains of South India with citrus undertones.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;26.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty5')">-</button>
                                <input type="text" id="qty5" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty5')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Nilgiri Black Tea', 26, 'qty5')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Card 6: Earl Grey -->
            <div class="tea-card">
                <div class="tea-img-wrap">
                    <img src='<%= ResolveUrl("~/images/T2.jpg") %>' alt="Earl Grey" onerror="this.src='/images/T2.jpg';" />
                    <span class="card-badge">Citrus</span>
                </div>
                <div class="tea-card-content">
                    <div class="tags-list">
                        <span class="tag-pill">Bergamot</span>
                        <span class="tag-pill">Aromatic</span>
                    </div>
                    <h3 class="tea-item-title">Earl Grey</h3>
                    <p class="tea-item-desc">Classic black tea infused with the refreshing and distinct citrusy aroma of pure cold-pressed bergamot.</p>
                    <div class="tea-footer-row">
                        <span class="item-price">&#8377;22.00</span>
                        <div class="controls-group">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="decreaseQty('qty6')">-</button>
                                <input type="text" id="qty6" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="increaseQty('qty6')">+</button>
                            </div>
                            <button type="button" class="btn-cart-add" onclick="addToCart('Earl Grey', 22, 'qty6')">
                                <i class="fa-solid fa-basket-shopping"></i>Add
                            </button>
                        </div>
                    </div>
                </div>
            </div>

        </div>

        <!-- Add to Cart Message -->
        <div id="teaMessage" role="alert"></div>

    </div>

    <!-- Stepper & Add to Cart JavaScript -->
    <script type="text/javascript">
function increaseQty(qtyId) {
    var qtyElement = document.getElementById(qtyId);
    if (!qtyElement) return;

    var qty = parseInt(qtyElement.value, 10) || 1;
    if (qty < 99) {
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
    var messageElement = document.getElementById("teaMessage");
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
