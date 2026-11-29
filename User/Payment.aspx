<%@ Page Title="Payment - TeaMart" Language="C#" MasterPageFile="~/User/Site1.Master" AutoEventWireup="true" CodeFile="Payment.aspx.cs" Inherits="TeaMart.User.Payment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .payment-page-bg {
            background-color: #F4F7FB;
            min-height: 90vh;
            padding: 50px 15px 70px 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
        }

        .payment-card-custom {
            background-color: #FFFFFF;
            border-radius: 16px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.05);
            border: 1px solid #ECEFF2;
            width: 100%;
            max-width: 540px;
            padding: 40px 45px;
            margin: 0 auto;
        }

        .section-main-title {
            font-size: 19px;
            font-weight: 800;
            color: #1A202C;
            text-align: center;
            margin-bottom: 20px;
        }

        .cod-payment-method {
            border: 2px solid #F5B01E;
            background-color: #FFFCF5;
            border-radius: 10px;
            width: 145px;
            padding: 12px 10px;
            margin: 0 auto 28px auto;
            text-align: center;
            box-shadow: 0 4px 12px rgba(245, 176, 30, 0.15);
        }

            .cod-payment-method svg {
                width: 26px;
                height: 26px;
                color: #8D7B48;
                margin: 0 auto 6px auto;
                display: block;
            }

            .cod-payment-method span {
                font-size: 11.5px;
                font-weight: 700;
                color: #2D3748;
                display: block;
            }

        /* Order Summary Box */
        .order-summary-box {
            background-color: #F8FAFC;
            border: 1px solid #E2E8F0;
            border-radius: 10px;
            padding: 14px 16px;
            margin-bottom: 24px;
        }

        .summary-heading {
            font-size: 12px;
            font-weight: 800;
            color: #174226;
            text-transform: uppercase;
            letter-spacing: 0.4px;
            margin-bottom: 10px;
        }

        .summary-item {
            display: flex;
            justify-content: space-between;
            font-size: 12.5px;
            color: #334155;
            padding: 5px 0;
            border-bottom: 1px dashed #E2E8F0;
        }

            .summary-item:last-child {
                border-bottom: none;
            }

        .section-sub-title {
            font-size: 15px;
            font-weight: 800;
            color: #1A202C;
            margin-bottom: 14px;
        }

        .field-label-sm {
            font-size: 11.5px;
            font-weight: 700;
            color: #718096;
            margin-bottom: 5px;
            display: block;
        }

        .payment-input {
            width: 100%;
            border: 1.5px solid #E2E8F0;
            border-radius: 6px;
            padding: 9px 12px;
            font-size: 13px;
            color: #2D3748;
            outline: none;
            margin-bottom: 14px;
            background-color: #FFFFFF;
            transition: border-color 0.2s;
            box-sizing: border-box;
        }

            .payment-input:focus {
                border-color: #F5B01E;
            }

            .payment-input[readonly] {
                background-color: #F1F4F8;
                color: #4A5568;
                cursor: not-allowed;
            }

        /* Star Rating */
        .star-rating-box {
            display: flex;
            gap: 8px;
            margin-bottom: 16px;
        }

        .star-btn {
            background: none;
            border: none;
            padding: 0;
            cursor: pointer;
            color: #F5B01E;
            transition: transform 0.15s;
        }

            .star-btn:hover {
                transform: scale(1.15);
            }

            .star-btn svg {
                width: 24px;
                height: 24px;
                display: block;
            }

        .review-textarea {
            width: 100%;
            border: 1.5px solid #E2E8F0;
            border-radius: 6px;
            padding: 10px 12px;
            font-size: 12.5px;
            color: #2D3748;
            outline: none;
            resize: vertical;
            min-height: 85px;
            margin-bottom: 22px;
            box-sizing: border-box;
        }

            .review-textarea:focus {
                border-color: #F5B01E;
            }

        .btn-place-order {
            background-color: #F5B01E;
            color: #1A202C;
            font-size: 13.5px;
            font-weight: 800;
            padding: 13px 0;
            width: 100%;
            border-radius: 8px;
            border: none;
            cursor: pointer;
            transition: background-color 0.2s;
        }

            .btn-place-order:hover {
                background-color: #E29E10;
            }

        .alert-msg {
            display: block;
            padding: 11px 14px;
            border-radius: 8px;
            font-size: 12.5px;
            font-weight: 600;
            margin-bottom: 18px;
        }

        .alert-error {
            background-color: #FEE2E2;
            color: #991B1B;
            border: 1px solid #FECACA;
        }

        .alert-success {
            background-color: #D1FAE5;
            color: #065F46;
            border: 1px solid #A7F3D0;
        }

        @media (max-width: 576px) {
            .payment-card-custom {
                padding: 26px 20px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="payment-page-bg">
        <div class="payment-card-custom">

            <asp:Label ID="lblAlert" runat="server" Visible="false" EnableViewState="false" />

            <!-- 1. Choose Your Payment Method -->
            <div class="section-main-title">Choose Your Payment Method</div>
            <div class="cod-payment-method">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <rect x="2" y="6" width="20" height="12" rx="2"></rect>
                    <circle cx="12" cy="12" r="2"></circle>
                    <path d="M6 12h.01M18 12h.01"></path>
                </svg>
                <span>Cash on Delivery</span>
            </div>

            <!-- Selected Cart Items Preview -->
            <div class="order-summary-box">
                <div class="summary-heading">Order Items (<asp:Literal ID="litItemCount" runat="server" Text="0" />)</div>
                <asp:Repeater ID="rptOrderSummary" runat="server">
                    <ItemTemplate>
                        <div class="summary-item">
                            <span><%#: Eval("ProductName") %> &times; <%# Eval("Quantity") %></span>
                            <strong>&#8377;<%# FormatAmount(Eval("TotalPrice")) %></strong>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <!-- 2. Confirm Your Details -->
            <div class="section-sub-title">Confirm Your Details</div>

            <label class="field-label-sm">Email:</label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="payment-input" TextMode="Email" placeholder="Enter your email" />

            <label class="field-label-sm">Address:</label>
            <asp:TextBox ID="txtAddress" runat="server" CssClass="payment-input" placeholder="Enter full delivery address" />

            <label class="field-label-sm">Pincode:</label>
            <asp:TextBox ID="txtPincode" runat="server" CssClass="payment-input" MaxLength="10" placeholder="Enter pincode" />

            <label class="field-label-sm">Total Payment (&#8377;):</label>
            <asp:TextBox ID="txtTotalPayment" runat="server" CssClass="payment-input" ReadOnly="true" />

            <!-- 3. Rate Your Experience -->
            <div class="section-sub-title" style="text-align:center; margin-top: 22px;">Rate Your Experience</div>
            <label class="field-label-sm">Rating (1 to 5 stars):</label>
            <asp:HiddenField ID="hfRating" runat="server" Value="5" />
            <div class="star-rating-box" id="starContainer">
                <button type="button" class="star-btn" onclick="setRating(1)" aria-label="1 Star">
                    <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </button>
                <button type="button" class="star-btn" onclick="setRating(2)" aria-label="2 Stars">
                    <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </button>
                <button type="button" class="star-btn" onclick="setRating(3)" aria-label="3 Stars">
                    <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </button>
                <button type="button" class="star-btn" onclick="setRating(4)" aria-label="4 Stars">
                    <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </button>
                <button type="button" class="star-btn" onclick="setRating(5)" aria-label="5 Stars">
                    <svg viewBox="0 0 24 24" fill="currentColor"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </button>
            </div>

            <label class="field-label-sm">Review:</label>
            <asp:TextBox ID="txtReview" runat="server" TextMode="MultiLine" CssClass="review-textarea" placeholder="Write your feedback here..." />

            <!-- 4. Submit Button -->
            <asp:Button ID="btnPlaceOrder"
                runat="server"
                Text="Place Order & Submit Review"
                CssClass="btn-place-order"
                OnClick="btnPlaceOrder_Click" />

        </div>
    </div>

    <script type="text/javascript">
        function setRating(rating) {
    var hf = document.getElementById('<%= hfRating.ClientID %>');
    if (hf) {
        hf.value = rating;
    }
    var buttons = document.querySelectorAll("#starContainer .star-btn");
    buttons.forEach(function (btn, index) {
        btn.style.color = (index < rating) ? "#F5B01E" : "#CBD5E1";
    });
}
</script>
</asp:Content>