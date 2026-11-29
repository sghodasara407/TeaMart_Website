<%@ Page Title="Update Offer" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" CodeFile="Update_offers.aspx.cs" Inherits="TeaMart.Admin.Update_offers" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .update-offer-page {
            padding: 20px;
            min-height: 80vh;
            background: #faf9f5;
            font-family: Arial, Helvetica, sans-serif;
        }

        .back-btn-wrapper {
            max-width: 480px;
            margin: 10px auto 20px auto;
        }

        .btn-back {
            display: inline-block;
            background-color: #1a73e8;
            color: #ffffff !important;
            padding: 8px 18px;
            border-radius: 6px;
            font-size: 13.5px;
            font-weight: 500;
            text-decoration: none !important;
            transition: background-color 0.2s ease;
        }

        .btn-back:hover {
            background-color: #1557b0;
        }

        .form-wrapper {
            display: flex;
            justify-content: center;
            align-items: flex-start;
            width: 100%;
        }

        .form-card-container {
            width: 480px;
            max-width: 100%;
            background: #ffffff;
            border-radius: 14px;
            padding: 32px 30px;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.06);
            border: 1px solid #f1f0ea;
            box-sizing: border-box;
        }

        .form-title {
            text-align: center;
            font-weight: 700;
            color: #1e2530;
            margin: 0 0 24px 0;
            font-size: 22px;
        }

        .form-group-item {
            margin-bottom: 16px;
        }

        .field-label {
            display: block;
            margin-bottom: 6px;
            font-weight: 600;
            color: #333d4b;
            font-size: 12.5px;
        }

        .custom-control {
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
            font-family: inherit;
        }

        .custom-control:focus {
            border-color: #1a73e8;
            box-shadow: 0 0 0 3px rgba(26, 115, 232, 0.15);
        }

        textarea.custom-control {
            min-height: 80px;
            resize: vertical;
        }

        .category-hint {
            margin-top: 6px;
            padding: 8px 11px;
            background-color: #eef6ff;
            border: 1px solid #cfe2ff;
            border-radius: 6px;
            font-size: 12px;
            color: #084298;
        }

        /* Current Image Preview Panel */
        .preview-box {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-top: 10px;
            padding: 10px 14px;
            background-color: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
        }

        .preview-label {
            font-size: 11.5px;
            font-weight: 600;
            color: #64748b;
        }

        .current-img-preview {
            width: 75px;
            height: 55px;
            object-fit: cover;
            border-radius: 6px;
            border: 1px solid #cbd5e1;
            background-color: #ffffff;
            display: block;
        }

        /* Update Button (Green Accent) */
        .btn-submit-main {
            display: block;
            width: 100%;
            padding: 11px;
            background-color: #15803d;
            color: #ffffff;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: background-color 0.2s ease;
            margin-top: 10px;
        }

        .btn-submit-main:hover {
            background-color: #166534;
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

        /* Dark Theme Support */
        html[data-bs-theme="dark"] .form-card-container {
            background: #2b3035;
            border-color: #3a3f45;
            box-shadow: 0 4px 18px rgba(0, 0, 0, 0.25);
        }

        html[data-bs-theme="dark"] .form-title,
        html[data-bs-theme="dark"] .field-label {
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .custom-control {
            background-color: #1e2124;
            border-color: #495057;
            color: #f8fafc;
        }

        html[data-bs-theme="dark"] .preview-box {
            background-color: #1e2124;
            border-color: #495057;
        }

        html[data-bs-theme="dark"] .preview-label {
            color: #94a3b8;
        }

        html[data-bs-theme="dark"] .current-img-preview {
            border-color: #495057;
        }

        html[data-bs-theme="dark"] .category-hint {
            background-color: #1e293b;
            border-color: #334155;
            color: #93c5fd;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="update-offer-page">
        
        <!-- Back Link -->
        <div class="back-btn-wrapper">
            <asp:HyperLink 
                ID="lnkBack" 
                runat="server" 
                NavigateUrl="~/Admin/Offers.aspx" 
                CssClass="btn-back">
                &larr; Back to Offers
            </asp:HyperLink>
        </div>

        <div class="form-wrapper">
            <div class="form-card-container">
                <h3 class="form-title">Update Offer</h3>

                <asp:Label ID="lblMessage" runat="server" CssClass="form-message" Visible="false" EnableViewState="false"></asp:Label>
                <asp:HiddenField ID="hfOfferId" runat="server" />
                <asp:HiddenField ID="hfOldCategory" runat="server" />
                <asp:HiddenField ID="hfCurrentImage" runat="server" />

                <!-- Select Category -->
                <div class="form-group-item">
                    <label class="field-label">Select Category (Apply Discount To)</label>
                    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="custom-control" onchange="onUpdateOfferCategoryChange()">
                        <asp:ListItem Value="Tea" Text="Tea (All Tea Products)"></asp:ListItem>
                        <asp:ListItem Value="Coffee" Text="Coffee (All Coffee Products)"></asp:ListItem>
                        <asp:ListItem Value="All" Text="All Products (Both Tea &amp; Coffee)"></asp:ListItem>
                    </asp:DropDownList>
                    <div class="category-hint">
                        Updating this offer will immediately recalculate <strong>New_Price</strong> for all products in the selected category.
                    </div>
                </div>

                <!-- Offer Image Upload & Preview -->
                <div class="form-group-item">
                    <label class="field-label">Offer Image</label>
                    <asp:FileUpload ID="fuImage" runat="server" CssClass="custom-control" accept=".jpg,.jpeg,.png,.webp" />
                    
                    <div class="preview-box">
                        <span class="preview-label">Current Image:</span>
                        <asp:Image 
                            ID="imgPreview" 
                            runat="server" 
                            CssClass="current-img-preview" 
                            ImageUrl="~/images/T1.jpg" 
                            onerror="this.src='https://dummyimage.com/120x80/1e293b/fbbf24&text=SALE';" />
                    </div>
                </div>

                <!-- Title -->
                <div class="form-group-item">
                    <label class="field-label">Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="custom-control" placeholder="Enter title" MaxLength="150"></asp:TextBox>
                </div>

                <!-- Description -->
                <div class="form-group-item">
                    <label class="field-label">Description</label>
                    <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" CssClass="custom-control" placeholder="Enter description" MaxLength="500"></asp:TextBox>
                </div>

                <!-- Discount -->
                <div class="form-group-item">
                    <label class="field-label">Discount (%)</label>
                    <asp:TextBox ID="txtDiscount" runat="server" CssClass="custom-control" placeholder="Enter discount percentage (e.g. 20)"></asp:TextBox>
                </div>

                <!-- Valid From -->
                <div class="form-group-item">
                    <label class="field-label">Valid From</label>
                    <asp:TextBox ID="txtValidFrom" runat="server" TextMode="Date" CssClass="custom-control"></asp:TextBox>
                </div>

                <!-- Valid To -->
                <div class="form-group-item">
                    <label class="field-label">Valid To</label>
                    <asp:TextBox ID="txtValidTo" runat="server" TextMode="Date" CssClass="custom-control"></asp:TextBox>
                </div>

                <!-- Button Text -->
                <div class="form-group-item">
                    <label class="field-label">Button Text</label>
                    <asp:TextBox ID="txtButtonText" runat="server" CssClass="custom-control" placeholder="e.g. SHOP NOW"></asp:TextBox>
                </div>

                <!-- Redirect URL -->
                <div class="form-group-item">
                    <label class="field-label">Redirect Page URL</label>
                    <asp:TextBox ID="txtRedirectUrl" runat="server" CssClass="custom-control" placeholder="e.g. ~/User/Tea.aspx"></asp:TextBox>
                </div>

                <!-- Submit Button -->
                <asp:Button ID="btnUpdate" runat="server" Text="Update Offer &amp; Apply Discount" CssClass="btn-submit-main" CausesValidation="false" OnClick="btnUpdate_Click" />
            </div>
        </div>

    </div>

    <script type="text/javascript">
        function onUpdateOfferCategoryChange() {
            var ddl = document.getElementById('<%= ddlCategory.ClientID %>');
    var urlInput = document.getElementById('<%= txtRedirectUrl.ClientID %>');
    if (!ddl || !urlInput) return;

    if (ddl.value === "Tea") {
        urlInput.value = "~/User/Tea.aspx";
    } else if (ddl.value === "Coffee") {
        urlInput.value = "~/User/Coffee.aspx";
    } else {
        urlInput.value = "~/User/Home.aspx";
    }
}
</script>
</asp:Content>