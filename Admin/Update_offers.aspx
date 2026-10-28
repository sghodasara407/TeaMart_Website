<%@ Page Title="Update Offer" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<script runat="server">
    protected void btnUpdate_Click(object sender, EventArgs e)
    {
        try
        {
            string title = txtTitle.Text.Trim();
            string description = txtDescription.Text.Trim();
            string discount = txtDiscount.Text.Trim();
            string validFrom = txtValidFrom.Text.Trim();
            string validTo = txtValidTo.Text.Trim();

            if (string.IsNullOrEmpty(title) || string.IsNullOrEmpty(discount))
            {
                lblMessage.Text = "Please fill in all required fields (Title & Discount).";
                lblMessage.CssClass = "form-message text-danger";
                lblMessage.Visible = true;
                return;
            }

            // નવી ઈમેજ અપલોડ થાય તો હેન્ડલ કરવા માટે
            if (fuImage.HasFile)
            {
                string ext = System.IO.Path.GetExtension(fuImage.FileName).ToLower();
                if (ext == ".jpg" || ext == ".jpeg" || ext == ".png" || ext == ".webp")
                {
                    string folderPath = Server.MapPath("~/images/");
                    if (!System.IO.Directory.Exists(folderPath))
                    {
                        System.IO.Directory.CreateDirectory(folderPath);
                    }
                    string fileName = System.IO.Path.GetFileName(fuImage.FileName);
                    fuImage.SaveAs(System.IO.Path.Combine(folderPath, fileName));
                    hfCurrentImage.Value = fileName;
                }
                else
                {
                    lblMessage.Text = "Only JPG, JPEG, PNG, and WEBP formats are allowed.";
                    lblMessage.CssClass = "form-message text-danger";
                    lblMessage.Visible = true;
                    return;
                }
            }

            // સફળતાપૂર્વક અપડેટ થયા પછી Offers લિસ્ટ પર રીડાયરેક્ટ
            Response.Redirect("~/Admin/Offers.aspx");
        }
        catch (Exception ex)
        {
            lblMessage.Text = "An error occurred: " + ex.Message;
            lblMessage.CssClass = "form-message text-danger";
            lblMessage.Visible = true;
        }
    }
</script>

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

                <asp:Label ID="lblMessage" runat="server" CssClass="form-message" Visible="false"></asp:Label>
                <asp:HiddenField ID="hfOfferId" runat="server" Value="1" />
                <asp:HiddenField ID="hfCurrentImage" runat="server" Value="default-offer.jpg" />

                <!-- Offer Image Upload & Preview -->
                <div class="form-group-item">
                    <label class="field-label">Offer Image</label>
                    <asp:FileUpload ID="fuImage" runat="server" CssClass="custom-control" />
                    
                    <div class="preview-box">
                        <span class="preview-label">Current Image:</span>
                        <asp:Image 
                            ID="imgPreview" 
                            runat="server" 
                            CssClass="current-img-preview" 
                            ImageUrl="~/images/offer-banner.jpg" 
                            onerror="this.src='https://dummyimage.com/120x80/1e293b/fbbf24&text=SALE';" />
                    </div>
                </div>

                <!-- Title -->
                <div class="form-group-item">
                    <label class="field-label">Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="custom-control" Text="Monsoon Special Blend" placeholder="Enter title"></asp:TextBox>
                </div>

                <!-- Description -->
                <div class="form-group-item">
                    <label class="field-label">Description</label>
                    <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" CssClass="custom-control" Text="Get flat 20% off on all organic green & herbal tea packs." placeholder="Enter description"></asp:TextBox>
                </div>

                <!-- Discount -->
                <div class="form-group-item">
                    <label class="field-label">Discount (%)</label>
                    <asp:TextBox ID="txtDiscount" runat="server" CssClass="custom-control" Text="20" placeholder="Enter discount (e.g. 20)"></asp:TextBox>
                </div>

                <!-- Valid From -->
                <div class="form-group-item">
                    <label class="field-label">Valid From</label>
                    <asp:TextBox ID="txtValidFrom" runat="server" CssClass="custom-control" Text="01/10/2026" placeholder="DD/MM/YYYY"></asp:TextBox>
                </div>

                <!-- Valid To -->
                <div class="form-group-item">
                    <label class="field-label">Valid To</label>
                    <asp:TextBox ID="txtValidTo" runat="server" CssClass="custom-control" Text="31/10/2026" placeholder="DD/MM/YYYY"></asp:TextBox>
                </div>

                <!-- Submit Button -->
                <asp:Button ID="btnUpdate" runat="server" Text="Update Offer" CssClass="btn-submit-main" CausesValidation="false" OnClick="btnUpdate_Click" />
            </div>
        </div>

    </div>
</asp:Content>