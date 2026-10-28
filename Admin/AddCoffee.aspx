<%@ Page Title="Add Coffee" Language="C#" MasterPageFile="~/Admin/Site2.Master" AutoEventWireup="true" %>

<script runat="server">
    protected void btnAddCoffee_Click(object sender, EventArgs e)
    {
        try
        {
            string name = txtName.Text.Trim();
            string description = txtDescription.Text.Trim();
            string price = txtPrice.Text.Trim();
            string qty = txtQty.Text.Trim();

            // વેલિડેશન ચેક
            if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(price) || string.IsNullOrEmpty(qty))
            {
                lblMsg.Text = "Please fill in all required fields.";
                lblMsg.CssClass = "form-message text-danger";
                lblMsg.Visible = true;
                return;
            }

            // ઈમેજ અપલોડ હેન્ડલિંગ (જો અપલોડ કરેલ હોય તો)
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
                }
                else
                {
                    lblMsg.Text = "Only JPG, JPEG, PNG, and WEBP formats are allowed.";
                    lblMsg.CssClass = "form-message text-danger";
                    lblMsg.Visible = true;
                    return;
                }
            }

            // સફળતાપૂર્વક ઉમેરાયા પછી Coffee લિસ્ટિંગ પેજ પર રીડાયરેક્ટ
            Response.Redirect("~/Admin/Coffee.aspx");
        }
        catch (Exception ex)
        {
            lblMsg.Text = "An error occurred: " + ex.Message;
            lblMsg.CssClass = "form-message text-danger";
            lblMsg.Visible = true;
        }
    }
</script>

<asp:Content ID="ContentHead" ContentPlaceHolderID="head" runat="server">
    <style>
        .add-coffee-page {
            padding: 20px;
            min-height: 80vh;
            background: #faf9f5;
            font-family: Arial, Helvetica, sans-serif;
        }

        .back-btn-wrapper {
            max-width: 460px;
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
            width: 460px;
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

        /* Dark Theme Support */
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
    </style>

    <script type="text/javascript">
        function validateAddCoffeeForm() {
            var name = document.getElementById('<%= txtName.ClientID %>').value.trim();
            var price = document.getElementById('<%= txtPrice.ClientID %>').value.trim();
            var qty = document.getElementById('<%= txtQty.ClientID %>').value.trim();
            var fileInput = document.getElementById('<%= fuImage.ClientID %>');

            if (name === "") {
                alert("Please enter coffee name.");
                return false;
            }
            if (price === "" || isNaN(price)) {
                alert("Please enter a valid price.");
                return false;
            }
            if (qty === "" || isNaN(qty)) {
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
                    <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Name</label>
                    <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="Enter coffee name" MaxLength="150" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Description</label>
                    <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="Enter coffee description" MaxLength="500" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Price (₹)</label>
                    <asp:TextBox ID="txtPrice" runat="server" CssClass="form-control" placeholder="Enter price" />
                </div>

                <div class="form-group-item">
                    <label class="field-label">Quantity</label>
                    <asp:TextBox ID="txtQty" runat="server" CssClass="form-control" placeholder="Enter quantity" />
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
</asp:Content>