using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.Admin
{
    public partial class Tea : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindTeaData();
            }
        }

        private void BindTeaData()
        {
            ConnectionStringSettings connSettings = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (connSettings == null || string.IsNullOrWhiteSpace(connSettings.ConnectionString))
            {
                ShowMessage("Database connection string 'TeaMartDB' is missing in Web.config.", false);
                phNoData.Visible = true;
                return;
            }

            try
            {
                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    const string query = @"
                        SELECT 
                            Id, 
                            Image, 
                            Name, 
                            Description, 
                            Price AS OriginalPrice,
                            New_Price,
                            COALESCE(NULLIF(New_Price, 0), Price) AS Price, 
                            qty
                        FROM dbo.Tea
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptTea.DataSource = dt;
                            rptTea.DataBind();
                            phNoData.Visible = false;
                        }
                        else
                        {
                            rptTea.DataSource = null;
                            rptTea.DataBind();
                            phNoData.Visible = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Could not load tea list: " + ex.Message, false);
                phNoData.Visible = true;
            }
        }

        protected void rptTea_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteTea")
            {
                int teaId;
                if (!int.TryParse(Convert.ToString(e.CommandArgument), out teaId))
                {
                    ShowMessage("Invalid tea ID.", false);
                    return;
                }

                DeleteTea(teaId);
                BindTeaData();
            }
        }

        private void DeleteTea(int teaId)
        {
            ConnectionStringSettings connSettings = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (connSettings == null || string.IsNullOrWhiteSpace(connSettings.ConnectionString))
            {
                ShowMessage("Database connection string 'TeaMartDB' is missing in Web.config.", false);
                return;
            }

            try
            {
                string imagePath = null;

                using (SqlConnection con = new SqlConnection(connSettings.ConnectionString))
                {
                    con.Open();

                    using (SqlCommand getImgCmd = new SqlCommand("SELECT Image FROM dbo.Tea WHERE Id = @Id", con))
                    {
                        getImgCmd.Parameters.Add("@Id", SqlDbType.Int).Value = teaId;
                        object result = getImgCmd.ExecuteScalar();
                        if (result != null && result != DBNull.Value)
                        {
                            imagePath = result.ToString().Trim();
                        }
                    }

                    using (SqlCommand deleteCmd = new SqlCommand("DELETE FROM dbo.Tea WHERE Id = @Id", con))
                    {
                        deleteCmd.Parameters.Add("@Id", SqlDbType.Int).Value = teaId;
                        int rowsAffected = deleteCmd.ExecuteNonQuery();

                        if (rowsAffected > 0)
                        {
                            DeleteImageFile(imagePath);
                            ShowMessage("Tea deleted successfully.", true);
                        }
                        else
                        {
                            ShowMessage("Tea item not found.", false);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ShowMessage("Could not delete tea: " + ex.Message, false);
            }
        }

        private void DeleteImageFile(string imagePath)
        {
            if (string.IsNullOrWhiteSpace(imagePath))
                return;

            try
            {
                string virtualPath = imagePath.StartsWith("~/", StringComparison.Ordinal)
                    ? imagePath
                    : "~/Images/" + imagePath.TrimStart('/');

                if (virtualPath.StartsWith("~/Images/", StringComparison.OrdinalIgnoreCase))
                {
                    string physicalPath = Server.MapPath(virtualPath);
                    if (File.Exists(physicalPath))
                    {
                        File.Delete(physicalPath);
                    }
                }
            }
            catch
            {
                // Ignore image file deletion errors
            }
        }

        protected bool HasImage(object imgObj)
        {
            return imgObj != null && imgObj != DBNull.Value && !string.IsNullOrWhiteSpace(imgObj.ToString());
        }

        protected string GetImageUrl(object imgObj)
        {
            if (!HasImage(imgObj))
                return string.Empty;

            string path = imgObj.ToString().Trim();

            if (path.StartsWith("~/", StringComparison.Ordinal) ||
                path.StartsWith("/", StringComparison.Ordinal) ||
                path.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
                path.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
            {
                return ResolveUrl(path);
            }

            return ResolveUrl("~/Images/" + path);
        }

        protected string FormatText(object value)
        {
            if (value == null || value == DBNull.Value)
                return string.Empty;

            return value.ToString().Trim();
        }

        protected string FormatPrice(object value)
        {
            if (value == null || value == DBNull.Value)
                return "0";

            decimal price;
            if (decimal.TryParse(value.ToString().Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out price))
            {
                return price.ToString("0.##", CultureInfo.InvariantCulture);
            }

            return value.ToString().Trim();
        }

        protected bool HasOffer(object originalPriceObj, object newPriceObj)
        {
            if (originalPriceObj == null || originalPriceObj == DBNull.Value ||
                newPriceObj == null || newPriceObj == DBNull.Value)
                return false;

            decimal origPrice, newPrice;
            if (decimal.TryParse(originalPriceObj.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out origPrice) &&
                decimal.TryParse(newPriceObj.ToString(), NumberStyles.Any, CultureInfo.InvariantCulture, out newPrice))
            {
                return newPrice > 0m && newPrice < origPrice;
            }

            return false;
        }

        private void ShowMessage(string message, bool isSuccess)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.CssClass = isSuccess ? "status-msg status-success" : "status-msg status-error";
            lblMessage.Visible = true;
        }
    }
}