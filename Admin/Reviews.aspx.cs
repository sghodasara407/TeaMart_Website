using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Text;
using System.Web.UI;

namespace TeaMart.Admin
{
    public partial class Reviews : System.Web.UI.Page
    {
        private string GetConnectionString()
        {
            ConnectionStringSettings cs = ConfigurationManager.ConnectionStrings["TeaMartDB"];
            if (cs != null && !string.IsNullOrWhiteSpace(cs.ConnectionString))
            {
                return cs.ConnectionString;
            }

            return @"Data Source=(LocalDB)\MSSQLLocalDB;AttachDbFilename=|DataDirectory|\TeaMart.mdf;Integrated Security=True;Connect Timeout=30";
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadReviewsData();
            }
        }

        private void LoadReviewsData()
        {
            try
            {
                using (SqlConnection con = new SqlConnection(GetConnectionString()))
                {
                    con.Open();

                    const string ensureTableSql = @"
                        IF OBJECT_ID('dbo.Reviews', 'U') IS NULL
                        BEGIN
                            CREATE TABLE [dbo].[Reviews] (
                                [Id] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
                                [UserId] INT NOT NULL,
                                [UserEmail] NVARCHAR(255) NOT NULL,
                                [ProductName] NVARCHAR(MAX) NULL,
                                [Rating] INT NOT NULL,
                                [ReviewText] NVARCHAR(MAX) NULL,
                                [Created_at] DATETIME DEFAULT (GETDATE()) NULL
                            );
                        END";
                    using (SqlCommand tblCmd = new SqlCommand(ensureTableSql, con))
                    {
                        tblCmd.ExecuteNonQuery();
                    }

                    const string query = @"
                        SELECT Id, UserId, UserEmail, ProductName, Rating, ReviewText, Created_at
                        FROM dbo.Reviews
                        ORDER BY Id DESC";

                    using (SqlDataAdapter da = new SqlDataAdapter(query, con))
                    {
                        DataTable dt = new DataTable();
                        da.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptReviews.DataSource = dt;
                            rptReviews.DataBind();
                            phNoData.Visible = false;

                            double totalRating = 0;
                            int validCount = 0;

                            foreach (DataRow row in dt.Rows)
                            {
                                int r;
                                if (row["Rating"] != DBNull.Value && int.TryParse(row["Rating"].ToString(), out r))
                                {
                                    totalRating += r;
                                    validCount++;
                                }
                            }

                            double avg = validCount > 0 ? (totalRating / validCount) : 0.0;
                            lblAverageRating.Text = avg.ToString("0.0", CultureInfo.InvariantCulture);
                            litTotalReviews.Text = dt.Rows.Count.ToString(CultureInfo.InvariantCulture);
                        }
                        else
                        {
                            rptReviews.DataSource = null;
                            rptReviews.DataBind();
                            phNoData.Visible = true;
                            lblAverageRating.Text = "0.0";
                            litTotalReviews.Text = "0";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                lblError.Text = "Error loading reviews: " + Server.HtmlEncode(ex.Message);
                lblError.Visible = true;
                phNoData.Visible = true;
            }
        }

        protected string RenderStars(object ratingObj)
        {
            int rating = 0;
            if (ratingObj != null && ratingObj != DBNull.Value)
            {
                int.TryParse(ratingObj.ToString().Trim(), out rating);
            }

            if (rating < 0) rating = 0;
            if (rating > 5) rating = 5;

            StringBuilder sb = new StringBuilder();
            for (int i = 1; i <= 5; i++)
            {
                if (i <= rating)
                {
                    sb.Append("&#9733;"); // Filled star
                }
                else
                {
                    sb.Append("<span style='color:#cbd5e1;'>&#9733;</span>"); // Empty grey star
                }
            }
            return sb.ToString();
        }

        protected string GetSafeText(object val, string fallback)
        {
            if (val == null || val == DBNull.Value || string.IsNullOrWhiteSpace(val.ToString()))
                return fallback;

            return val.ToString().Trim();
        }

        protected string FormatDate(object dateObj)
        {
            if (dateObj == null || dateObj == DBNull.Value)
                return "-";

            DateTime dt;
            if (DateTime.TryParse(dateObj.ToString(), out dt))
                return dt.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);

            return "-";
        }
    }
}