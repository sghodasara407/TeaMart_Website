<%@ Page Title="Add Tea - TeaMart" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="AddTea.aspx.cs" Inherits="TeaMart.Admin.AddTea" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <style>
        .add-tea-page,
        .add-tea-page * {
            box-sizing: border-box;
        }

        .add-tea-page {
            width: 100%;
            min-height: 100%;
            padding: 25px 15px;
            background: #f2f4f8;
            font-family: Arial, Helvetica, sans-serif;
        }

        .add-tea-page .back-btn-wrapper {
            width: 100%;
            max-width: 500px;
            margin: 0 auto 15px auto;
        }

        .add-tea-page .form-wrapper {
            width: 100%;
            display: flex;
            justify-content: center;
            align-items: flex-start;
        }

        .add-tea-page .container1 {
            width: 100%;
            max-width: 500px;
            background: #ffffff;
            padding: 28px;
            border-radius: 14px;
            box-shadow: 0 5px 22px rgba(0, 0, 0, 0.08);
        }

        .add-tea-page .heading {
            text-align: center;
            color: #0d6efd;
            margin: 0 0 25px 0;
            font-size: 26px;
        }

        .add-tea-page .field-label {
            display: block;
            margin: 15px 0 7px;
            font-size: 14px;
            font-weight: 600;
            color: #333;
        }

        .add-tea-page .form-control {
            display: block;
            width: 100%;
            padding: 11px 12px;
            border: 1px solid #ced4da;
            border-radius: 6px;
            font-size: 14px;
            background: #fff;
            outline: none;
        }

        .add-tea-page .form-control:focus {
            border-color: #86b7fe;
            box-shadow: 0 0 0 3px rgba(13, 110, 253, 0.15);
        }

        .add-tea-page textarea.form-control {
            min-height: 100px;
            resize: vertical;
        }

        .add-tea-page .price-offer-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
        }

        .add-tea-page .offer-preview-box {
            margin-top: 12px;
            padding: 11px 14px;
            background: #eef6ff;
            border: 1px solid #cfe2ff;
            border-radius: 8px;
            font-size: 13px;
            color: #084298;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .add-tea-page .offer-preview-box strong {
            font-size: 15px;
            color: #0a58ca;
        }

        .add-tea-page .validation-error {
            display: block;
            color: #dc3545;
            font-size: 12px;
            margin-top: 5px;
        }

        .add-tea-page .validation-summary {
            color: #842029;
            background: #f8d7da;
            border: 1px solid #f5c2c7;
            border-radius: 6px;
            padding: 10px 14px;
            margin-bottom: 15px;
            font-size: 13px;
        }

        .add-tea-page .validation-summary ul {
            margin: 6px 0 0 18px;
            padding: 0;
        }

        .add-tea-page .status-error {
            display: block;
            color: #842029;
            background: #f8d7da;
            border: 1px solid #f5c2c7;
            border-radius: 6px;
            padding: 10px 12px;
            margin-bottom: 15px;
            font-size: 13px;
        }

        .add-tea-page .btn {
            display: inline-block;
            padding: 10px 18px;
            border: none;
            border-radius: 6px;
            font-size: 14px;
            font-weight: 600;
            text-align: center;
            text-decoration: none;
            cursor: pointer;
        }

        .add-tea-page .btn-primary {
            background: #0d6efd;
            color: #ffffff;
        }

        .add-tea-page .btn-primary:hover {
            background: #0b5ed7;
        }

        .add-tea-page .btn-insert {
            width: 100%;
            margin-top: 22px;
            padding: 12px;
        }

        @media (max-width: 480px) {
            .add-tea-page {
                padding: 15px 10px;
            }

            .add-tea-page .container1 {
                padding: 20px 16px;
            }

            .add-tea-page .heading {
                font-size: 23px;
            }

            .add-tea-page .price-offer-row {
                grid-template-columns: 1fr;
                gap: 0;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="add-tea-page">

        <div class="back-btn-wrapper">
            <asp:HyperLink
                ID="lnkBack"
                runat="server"
                NavigateUrl="~/Admin/Tea.aspx"
                CssClass="btn btn-primary"
                Text="&#8592; Back to Tea" />
        </div>

        <div class="form-wrapper">
            <div class="container1">

                <h2 class="heading">Add New Tea</h2>

                <asp:Label
                    ID="lblMessage"
                    runat="server"
                    Visible="false"
                    EnableViewState="false"
                    CssClass="status-error" />

                <asp:ValidationSummary
                    ID="ValidationSummary1"
                    runat="server"
                    ValidationGroup="AddTea"
                    HeaderText="Please fix the following errors:"
                    CssClass="validation-summary"
                    DisplayMode="BulletList" />

                <asp:Label
                    ID="lblImage"
                    runat="server"
                    Text="Tea Image:"
                    AssociatedControlID="fuImage"
                    CssClass="field-label" />

                <asp:FileUpload
                    ID="fuImage"
                    runat="server"
                    CssClass="form-control"
                    accept=".jpg,.jpeg,.png,.webp" />

                <asp:Label
                    ID="lblName"
                    runat="server"
                    Text="Tea Name:"
                    AssociatedControlID="txtName"
                    CssClass="field-label" />

                <asp:TextBox
                    ID="txtName"
                    runat="server"
                    CssClass="form-control"
                    MaxLength="100"
                    placeholder="Enter tea name" />

                <asp:RequiredFieldValidator
                    ID="rfvName"
                    runat="server"
                    ControlToValidate="txtName"
                    ErrorMessage="Tea name is required."
                    Text="Tea name is required."
                    CssClass="validation-error"
                    ValidationGroup="AddTea"
                    Display="Dynamic" />

                <asp:Label
                    ID="lblDescription"
                    runat="server"
                    Text="Description:"
                    AssociatedControlID="txtDescription"
                    CssClass="field-label" />

                <asp:TextBox
                    ID="txtDescription"
                    runat="server"
                    TextMode="MultiLine"
                    Rows="4"
                    MaxLength="1000"
                    CssClass="form-control"
                    placeholder="Enter tea description" />

                <asp:RequiredFieldValidator
                    ID="rfvDescription"
                    runat="server"
                    ControlToValidate="txtDescription"
                    ErrorMessage="Description is required."
                    Text="Description is required."
                    CssClass="validation-error"
                    ValidationGroup="AddTea"
                    Display="Dynamic" />

                <div class="price-offer-row">
                    <div>
                        <asp:Label
                            ID="lblPrice"
                            runat="server"
                            Text="Price (&#8377;):"
                            AssociatedControlID="txtPrice"
                            CssClass="field-label" />

                        <asp:TextBox
                            ID="txtPrice"
                            runat="server"
                            CssClass="form-control"
                            TextMode="Number"
                            min="0.01"
                            step="0.01"
                            placeholder="Enter price" />

                        <asp:RequiredFieldValidator
                            ID="rfvPrice"
                            runat="server"
                            ControlToValidate="txtPrice"
                            ErrorMessage="Price is required."
                            Text="Price is required."
                            CssClass="validation-error"
                            ValidationGroup="AddTea"
                            Display="Dynamic" />

                        <asp:RangeValidator
                            ID="rvPrice"
                            runat="server"
                            ControlToValidate="txtPrice"
                            MinimumValue="0.01"
                            MaximumValue="1000000"
                            Type="Double"
                            ErrorMessage="Price must be between 0.01 and 1,000,000."
                            Text="Enter a valid price greater than 0."
                            CssClass="validation-error"
                            ValidationGroup="AddTea"
                            Display="Dynamic" />
                    </div>

                    <div>
                        <asp:Label
                            ID="lblOffer"
                            runat="server"
                            Text="Offer (%):"
                            AssociatedControlID="txtOffer"
                            CssClass="field-label" />

                        <asp:TextBox
                            ID="txtOffer"
                            runat="server"
                            CssClass="form-control"
                            TextMode="Number"
                            min="0"
                            max="99"
                            step="1"
                            Text="0"
                            placeholder="e.g. 10" />

                        <asp:RangeValidator
                            ID="rvOffer"
                            runat="server"
                            ControlToValidate="txtOffer"
                            MinimumValue="0"
                            MaximumValue="99"
                            Type="Integer"
                            ErrorMessage="Offer percentage must be between 0 and 99."
                            Text="Offer must be 0 to 99%."
                            CssClass="validation-error"
                            ValidationGroup="AddTea"
                            Display="Dynamic" />
                    </div>
                </div>

                <div class="offer-preview-box">
                    <span>New Price (After Offer):</span>
                    <strong id="lblNewPricePreview">No Offer (&#8377;0.00)</strong>
                </div>

                <asp:Label
                    ID="lblQty"
                    runat="server"
                    Text="Quantity:"
                    AssociatedControlID="txtQty"
                    CssClass="field-label" />

                <asp:TextBox
                    ID="txtQty"
                    runat="server"
                    CssClass="form-control"
                    TextMode="Number"
                    min="0"
                    step="1"
                    placeholder="Enter available quantity" />

                <asp:RequiredFieldValidator
                    ID="rfvQty"
                    runat="server"
                    ControlToValidate="txtQty"
                    ErrorMessage="Quantity is required."
                    Text="Quantity is required."
                    CssClass="validation-error"
                    ValidationGroup="AddTea"
                    Display="Dynamic" />

                <asp:RangeValidator
                    ID="rvQty"
                    runat="server"
                    ControlToValidate="txtQty"
                    MinimumValue="0"
                    MaximumValue="1000000"
                    Type="Integer"
                    ErrorMessage="Quantity must be a non-negative whole number."
                    Text="Enter a valid whole-number quantity."
                    CssClass="validation-error"
                    ValidationGroup="AddTea"
                    Display="Dynamic" />

                <asp:Button
                    ID="btnInsert"
                    runat="server"
                    Text="Add Tea"
                    CssClass="btn btn-primary btn-insert"
                    ValidationGroup="AddTea"
                    CausesValidation="true"
                    OnClick="btnInsert_Click" />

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