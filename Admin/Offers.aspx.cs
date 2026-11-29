using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace TeaMart.Admin
{
    public partial class Offers : System.Web.UI.Page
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
                BindOffersData();
            }
        }

        private void BindOffersData()
        {
            using (SqlConnection con = new SqlConnection(GetConnectionString()))
            {
                const string query = @"
                    IF COL_LENGTH('dbo.Offers', 'Category') IS NULL
                    BEGIN
                        ALTER TABLE dbo.Offers ADD Category NVARCHAR(50) NULL;
                    END;

                    SELECT * FROM dbo.Offers ORDER BY Id DESC";

                using (SqlCommand cmd = new SqlCommand(query, con))
                {
                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptOffers.DataSource = dt;
                            rptOffers.DataBind();
                            trNoData.Visible = false;
                        }
                        else
                        {
                            rptOffers.DataSource = null;
                            rptOffers.DataBind();
                            trNoData.Visible = true;
                        }
                    }
                }
            }
        }

        protected void btnDelete_Command(object sender, CommandEventArgs e)
        {
            int offerId;
            if (e == null || e.CommandArgument == null || !int.TryParse(e.CommandArgument.ToString(), out offerId) || offerId <= 0)
            {
                return;
            }

            string deletedCategory = string.Empty;
            string deletedRedirectUrl = string.Empty;

            using (SqlConnection con = new SqlConnection(GetConnectionString()))
            {
                con.Open();

                // Ensure Category & New_Price columns exist safely
                const string ensureColsSql = @"
                    IF COL_LENGTH('dbo.Offers', 'Category') IS NULL
                    BEGIN
                        ALTER TABLE dbo.Offers ADD Category NVARCHAR(50) NULL;
                    END;

                    IF COL_LENGTH('dbo.Coffee', 'New_Price') IS NULL
                    BEGIN
                        ALTER TABLE dbo.Coffee ADD New_Price DECIMAL(18, 2) NULL;
                    END;";

                using (SqlCommand schemaCmd = new SqlCommand(ensureColsSql, con))
                {
                    schemaCmd.ExecuteNonQuery();
                }

                // 1. Fetch Category & RedirectUrl before deleting the offer
                const string fetchSql = "SELECT Category, RedirectUrl FROM dbo.Offers WHERE Id = @Id";
                using (SqlCommand fetchCmd = new SqlCommand(fetchSql, con))
                {
                    fetchCmd.Parameters.Add("@Id", SqlDbType.Int).Value = offerId;
                    using (SqlDataReader rdr = fetchCmd.ExecuteReader())
                    {
                        if (rdr.Read())
                        {
                            deletedCategory = rdr["Category"] != DBNull.Value ? rdr["Category"].ToString().Trim() : string.Empty;
                            deletedRedirectUrl = rdr["RedirectUrl"] != DBNull.Value ? rdr["RedirectUrl"].ToString().Trim() : string.Empty;
                        }
                    }
                }

                // 2. Delete the offer from dbo.Offers
                const string deleteSql = "DELETE FROM dbo.Offers WHERE Id = @Id";
                using (SqlCommand delCmd = new SqlCommand(deleteSql, con))
                {
                    delCmd.Parameters.Add("@Id", SqlDbType.Int).Value = offerId;
                    delCmd.ExecuteNonQuery();
                }

                // 3. Determine affected product tables (Tea / Coffee / All)
                bool affectTea = false;
                bool affectCoffee = false;

                if (deletedCategory.Equals("Tea", StringComparison.OrdinalIgnoreCase))
                {
                    affectTea = true;
                }
                else if (deletedCategory.Equals("Coffee", StringComparison.OrdinalIgnoreCase))
                {
                    affectCoffee = true;
                }
                else if (deletedCategory.Equals("All", StringComparison.OrdinalIgnoreCase))
                {
                    affectTea = true;
                    affectCoffee = true;
                }
                else
                {
                    // Fallback for older offers without Category column value
                    if (deletedRedirectUrl.IndexOf("Coffee", StringComparison.OrdinalIgnoreCase) >= 0)
                        affectCoffee = true;
                    else if (deletedRedirectUrl.IndexOf("Tea", StringComparison.OrdinalIgnoreCase) >= 0)
                        affectTea = true;
                    else
                    {
                        affectTea = true;
                        affectCoffee = true;
                    }
                }

                // 4. Re-apply latest remaining active offer or reset New_Price = NULL
                if (affectTea)
                {
                    RecalculateCategoryPrices(con, "dbo.Tea", "Tea");
                }

                if (affectCoffee)
                {
                    RecalculateCategoryPrices(con, "dbo.Coffee", "Coffee");
                }
            }

            BindOffersData();

            string safeMsg = HttpUtility.JavaScriptStringEncode("Offer deleted and product prices updated!");
            ClientScript.RegisterStartupScript(GetType(), "offerDeleted", "alert('" + safeMsg + "');", true);
        }

        private void RecalculateCategoryPrices(SqlConnection con, string tableName, string categoryName)
        {
            decimal remainingDiscount = 0m;

            const string findActiveOfferSql = @"
                SELECT TOP 1 Discount
                FROM dbo.Offers
                WHERE (
                        Category = @Cat
                        OR Category = 'All'
                        OR (Category IS NULL AND (RedirectUrl LIKE '%' + @Cat + '%' OR RedirectUrl LIKE '%Home%'))
                      )
                  AND (ValidTo IS NULL OR CAST(ValidTo AS DATE) >= CAST(GETDATE() AS DATE))
                ORDER BY Id DESC";

            using (SqlCommand findCmd = new SqlCommand(findActiveOfferSql, con))
            {
                findCmd.Parameters.Add("@Cat", SqlDbType.NVarChar, 50).Value = categoryName;
                object res = findCmd.ExecuteScalar();
                if (res != null && res != DBNull.Value)
                {
                    string rawPct = res.ToString().Replace("%", "").Trim();
                    decimal parsedPct;
                    if (decimal.TryParse(rawPct, NumberStyles.Any, CultureInfo.InvariantCulture, out parsedPct) &&
                        parsedPct > 0m && parsedPct <= 99m)
                    {
                        remainingDiscount = parsedPct;
                    }
                }
            }

            string updateSql;
            if (remainingDiscount > 0m)
            {
                updateSql = @"
                    UPDATE " + tableName + @"
                    SET New_Price = CASE
                        WHEN ROUND(CAST(Price AS DECIMAL(18, 2)) - (CAST(Price AS DECIMAL(18, 2)) * @Pct / 100.0), 2) < 0.01 THEN 0.01
                        ELSE ROUND(CAST(Price AS DECIMAL(18, 2)) - (CAST(Price AS DECIMAL(18, 2)) * @Pct / 100.0), 2)
                    END
                    WHERE Price > 0";
            }
            else
            {
                updateSql = "UPDATE " + tableName + " SET New_Price = NULL";
            }

            using (SqlCommand upCmd = new SqlCommand(updateSql, con))
            {
                if (remainingDiscount > 0m)
                {
                    SqlParameter pctParam = upCmd.Parameters.Add("@Pct", SqlDbType.Decimal);
                    pctParam.Precision = 5;
                    pctParam.Scale = 2;
                    pctParam.Value = remainingDiscount;
                }

                upCmd.ExecuteNonQuery();
            }
        }
    }
}