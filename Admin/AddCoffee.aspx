<%@ Page Title="Add Coffee" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="AddCoffee.aspx.cs" Inherits="TeaMart.Admin.AddCoffee" %>
<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .add-coffee-page {
            padding: 20px;
            min-height: 80vh;
            background: #faf9f5;
            font-family: Arial, Helvetica, sans-serif;
        }

        .back-btn-wrapper {
            max-width: 480px;
            margin: 10px auto 20px auto;
        }

        .back-coffee-btn {
            display: inline-block;
            padding: 8px 18px;
            background-color: #1a73e8;
            color: #fff !important;
            border-radius: 6px;
            text-decoration: none !important;
            font-size: 13.5px;
            font-weight: 500;
            transition: background-color 0.2s ease;
        }

        .back-coffee-btn:hover {
            background-color: #1557b0;
        }

        .form-wrapper {
            display: flex;
            justify-content: center;
            align-items: flex-start;
            width: 100%;
        }

        .container1 {
            width: 480px;
            max-width: 100%;
            background: #ffffff;
            padding: 32px 30px;
            border-radius: 14px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.06);
            border: 1px solid #f1f0ea;
            box-sizing: border-box;
        }

        .container1 h2 {
            text-align: center;
            margin: 0 0 24px;
            color: #1e2530;
            font-size: 22px;
            font-weight: 700;
        }

        .field-label {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
            color: #333d4b;
            font-size: 12.5px;
        }

        .form-group-item {
            margin-bottom: 16px;
        }

        .price-offer-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
            margin-bottom: 12px;
        }

        .offer-preview-box {
            margin-bottom: 16px;
            padding: 10px 14px;
            background: #eef6ff;
            border: 1px solid #cfe2ff;
            border-radius: 8px;
            font-size: 13px;
            color: #084298;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .offer-preview-box strong {
            font-size: 14.5px;
            color: #0a58ca;
        }

        .container1 .form-control {
            display: block;
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            box-sizing: border-box;
            font-size: 13.5px;
            background: #ffffff;
            color: #1e293b;
            outline: none;
            transition: border-color 0.2s ease;
        }

        .container1 .form-control:focus {
            border-color: #1a73e8;
            box-shadow: 0 0 0 3px rgba(26, 115, 232, 0.15);
        }

        .container1 textarea.form-control {
            min-height: 85px;
            resize: vertical;
        }

        .container1 .btn-submit {
            display: block;
            width: 100%;
            padding: 11px;
            background-color: #1a73e8;
            color: #ffffff;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: background-color 0.2s ease;
            margin-top: 10px;
        }

        .container1 .btn-submit:hover {
            background-color: #1557b0;
        }

        .form-message {
            display: block;
            margin-bottom: 15px;
            text-align: center;
            font-size: 13px;
            font-weight: 600;
            padding: 8px;
            border-radius: 5px;
        }

        .text-danger {
            background-color: #fef2f2;
            color: #dc2626;
            border: 1px solid #fee2e2;
        }

        html[data-bs-theme="dark"] .container1 {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .container1 h2,
        html[data-bs-theme="dark"] .field-label {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .container1 .form-control {
            background-color: #1e2124;
            border-color: #495057;
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .offer-preview-box {
            background-color: #1e293b;
            border-color: #334155;
            color: #93c5fd;
        }

        html[data-bs-theme="dark"] .offer-preview-box strong {
            color: #60a5fa;
        }

        @media (max-width: 480px) {
            .price-offer-row {
                grid-template-columns: 1fr;
                gap: 12px;
            }
        }
    </style>

    <script type="text/javascript">
function validateAddCoffeeForm() {
    var name = document.getElementById('<%= txtName.ClientID %>').value.trim();
            var price = document.getElementById('<%= txtPrice.ClientID %>').value.trim();
            var offer = document.getElementById('<%= txtOffer.ClientID %>').value.trim();
            var qty = document.getElementById('<%= txtQty.ClientID %>').value.trim();
            var fileInput = document.getElementById('<%= fuImage.ClientID %>');

            if (name === "") {
                alert("Please enter coffee name.");
                return false;
            }
            if (price === "" || isNaN(price) || parseFloat(price) <= 0) {
                alert("Please enter a valid price greater than 0.");
                return false;
            }
            if (offer !== "") {
                var offerVal = parseInt(offer, 10);
                if (isNaN(offerVal) || offerVal < 0 || offerVal > 99) {
                    alert("Offer percentage must be between 0 and 99.");
                    return false;
                }
            }
            if (qty === "" || isNaN(qty) || parseInt(qty, 10) < 0) {
                alert("Please enter a valid quantity.");
                return false;
            }

            if (fileInput.value !== '') {
                var extension = fileInput.value.split('.').pop().toLowerCase();
                var allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

                if (allowedExtensions.indexOf(extension) === -1) {
                    alert('Only JPG, JPEG, PNG and WEBP images are allowed.');
                    return false;
                }
            }

            return true;
        }
    </script>
</asp:Content>

<asp:Content ID="ContentMain" ContentPlaceHolderID="MainContent" runat="server">
    <div class="add-coffee-page">

        <div class="back-btn-wrapper">
            <asp:HyperLink 
                ID="lnkBack" 
                runat="server" 
                NavigateUrl="~/Admin/Coffee.aspx" 
                CssClass="back-coffee-btn">
                &larr; Back to Coffee
            </asp:HyperLink>
        </div>

        <div class="form-wrapper">
            <div class="container1">
                <h2>Add Coffee</h2>

                <asp:Label ID="lblMsg" runat="server" CssClass="form-message" Visible="false" />

                <div class="form-group-item">
                    <label class="field-label">Coffee Image</label>
                    <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,.webp" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="Enter coffee name" MaxLength="150" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Description</label>
                    <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="Enter coffee description" MaxLength="500" />
                </div>

                <div class="price-offer-row">
                    <div>
                        <label class="field-label">Price (&#8377;)</label>
                        <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" TextMode="Number" min="0.01" step="0.01" placeholder="Enter price" />
                    </div>

                    <div>
                        <label class="field-label">Offer (%)</label>
                        <asp:TextBox ID="txtOffer" runat="server" CssClass="form-control" TextMode="Number" min="0" max="99" step="1" Text="0" placeholder="e.g. 10" />
                    </div>
                </div>

                <div class="offer-preview-box">
                    <span>New Price (After Offer):</span>
                    <strong id="lblNewPricePreview">No Offer (&#8377;0.00)</strong>
                </div>

                <div class="form-group-item">
                    <label class="field-label">Quantity</label>
                    <asp:TextBox ID="txtQty" runat="server" CssClass="form-control" TextMode="Number" min="0" step="1" placeholder="Enter quantity" />
                </div>

                <asp:Button ID="btnAddCoffee" runat="server"
                    Text="Add Coffee"
                    CssClass="btn-submit"
                    CausesValidation="false"
                    OnClientClick="return validateAddCoffeeForm();"
                    OnClick="btnAddCoffee_Click" />
            </div>
        </div>

    </div>

    <script type="text/javascript">
        (function () {
            var priceInput = document.getElementById('<%= txtPrice.ClientID %>');
            var offerInput = document.getElementById('<%= txtOffer.ClientID %>');
            var previewEl = document.getElementById('lblNewPricePreview');

            function updateNewPricePreview() {
                if (!priceInput || !offerInput || !previewEl) return;

                var basePrice = parseFloat(priceInput.value) || 0;
                var offerPct = parseInt(offerInput.value, 10) || 0;

                if (offerPct < 0) offerPct = 0;
                if (offerPct > 99) offerPct = 99;

                if (offerPct > 0 && basePrice > 0) {
                    var discount = (basePrice * offerPct) / 100;
                    var newPrice = Math.max(0.01, basePrice - discount);
                    previewEl.innerHTML = "&#8377;" + newPrice.toFixed(2) + " (" + offerPct + "% OFF)";
                } else {
                    previewEl.innerHTML = "No Offer (&#8377;" + basePrice.toFixed(2) + ")";
                }
            }

            if (priceInput) priceInput.addEventListener('input', updateNewPricePreview);
            if (offerInput) offerInput.addEventListener('input', updateNewPricePreview);
            updateNewPricePreview();
        })();
    </script>
</asp:Content>