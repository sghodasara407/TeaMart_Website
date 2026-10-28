<%@ Page Title="Cart - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />

    <style>
        .cart-page-bg {
            background-color: #faf9f5;
            min-height: 100vh;
            padding: 40px 0 80px 0;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .cart-wrapper {
            max-width: 860px;
            margin: 0 auto;
            padding: 0 20px;
        }

        /* Top Header */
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

        /* Main Cart Card */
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

        /* Cart Item Row */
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
            width: 80px;
            height: 80px;
            border-radius: 10px;
            object-fit: cover;
            border: 1px solid #f1f3f5;
            background-color: #f8fafc;
        }

        .cart-item-title {
            font-size: 15.5px;
            font-weight: 700;
            color: #1e293b;
            margin-bottom: 5px;
        }

        .cart-item-price {
            font-size: 15px;
            font-weight: 700;
            color: #174226;
        }

        /* Action Controls (Stepper & Delete) */
        .item-actions-wrap {
            display: flex;
            align-items: center;
            gap: 14px;
        }

        /* Stepper Quantity Box */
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
            color: #64748b;
            font-size: 13px;
            font-weight: 600;
            width: 28px;
            height: 100%;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: background-color 0.15s;
            padding: 0;
        }

        .stepper-btn:hover {
            background-color: #f1f5f9;
            color: #1e293b;
        }

        .stepper-input {
            width: 34px;
            text-align: center;
            border: none;
            font-size: 13px;
            font-weight: 700;
            color: #1e293b;
            outline: none;
            background: transparent;
            padding: 0;
        }

        /* Remove Button */
        .btn-remove-item {
            background-color: #fef2f2;
            color: #ef4444;
            border: 1px solid #fee2e2;
            width: 34px;
            height: 34px;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .btn-remove-item:hover {
            background-color: #fee2e2;
            color: #dc2626;
        }

        /* Summary & Checkout Footer */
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
            font-size: 14px;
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

        /* Responsive */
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
            
            <!-- Header -->
            <div class="cart-header">
                <h1>Shopping Cart</h1>
                <p>Review your selected items before proceeding to payment.</p>
            </div>

            <!-- Cart Box -->
            <div class="cart-card">
                <div class="cart-list">

                    <!-- Sample Item 1 -->
                    <div class="cart-item-row">
                        <div class="item-details-wrap">
                            <img src='<%= ResolveUrl("~/images/T1.jpg") %>' 
                                 class="cart-item-img" 
                                 alt="Assam CTC Black Tea" 
                                 onerror="this.src='https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=200';" />
                            <div>
                                <div class="cart-item-title">Assam CTC Black Tea</div>
                                <div class="cart-item-price">&#8377;24.00</div>
                            </div>
                        </div>

                        <div class="item-actions-wrap">
                            <div class="stepper-box">
                                <button type="button" class="stepper-btn" onclick="updateCartQty('qty_1', -1)">-</button>
                                <input type="text" id="qty_1" class="stepper-input" value="1" readonly />
                                <button type="button" class="stepper-btn" onclick="updateCartQty('qty_1', 1)">+</button>
                            </div>
                            <button type="button" class="btn-remove-item" title="Remove Item" onclick="return confirm('Remove this item from your cart?');">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </div>
                    </div>

                </div>

                <!-- Footer Checkout Row -->
                <div class="cart-footer-row">
                    <div>
                        <div class="cart-total-label">Subtotal</div>
                        <div class="cart-total-val">&#8377;24.00</div>
                    </div>
                    <a href="Payment.aspx" class="btn-checkout">
                        Proceed to Checkout <i class="fa-solid fa-arrow-right ms-1"></i>
                    </a>
                </div>

            </div>

        </div>
    </div>

    <!-- Stepper Logic -->
    <script type="text/javascript">
function updateCartQty(inputId, change) {
    var input = document.getElementById(inputId);
    if (!input) return;

    var val = parseInt(input.value, 10) || 1;
    val = val + change;

    if (val >= 1 && val <= 99) {
        input.value = val;
    }
        }
    </script>
</asp:Content>