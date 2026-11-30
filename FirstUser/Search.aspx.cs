using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

namespace TeaMart.FirstUser
{
    public partial class Search : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string query = Request.QueryString["query"];

                if (!string.IsNullOrWhiteSpace(query))
                {
                    query = query.Trim();
                    lblSearchQuery.Text = Server.HtmlEncode(query);
                    lblNotFoundQuery.Text = Server.HtmlEncode(query);
                    SearchProducts(query);
                }
                else
                {
                    lblSearchQuery.Text = "";
                    lblNotFoundQuery.Text = "";
                    pnlResults.Visible = false;
                    pnlNotFound.Visible = true;
                }
            }
        }

        private void SearchProducts(string searchTerm)
        {
            string connStr = ConfigurationManager.ConnectionStrings["TeaMartDB"].ConnectionString;

            using (SqlConnection con = new SqlConnection(connStr))
            {
                con.Open();

                string teaSelect = BuildTableSelectQuery(con, "Tea", "Tea");
                string coffeeSelect = BuildTableSelectQuery(con, "Coffee", "Coffee");

                string sql = teaSelect + " UNION ALL " + coffeeSelect;

                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.Parameters.AddWithValue("@SearchTerm", "%" + searchTerm + "%");

                    using (SqlDataAdapter sda = new SqlDataAdapter(cmd))
                    {
                        DataTable dt = new DataTable();
                        sda.Fill(dt);

                        if (dt.Rows.Count > 0)
                        {
                            rptSearchResults.DataSource = dt;
                            rptSearchResults.DataBind();
                            pnlResults.Visible = true;
                            pnlNotFound.Visible = false;
                        }
                        else
                        {
                            pnlResults.Visible = false;
                            pnlNotFound.Visible = true;
                        }
                    }
                }
            }
        }

        private string BuildTableSelectQuery(SqlConnection con, string tableName, string categoryLabel)
        {
            HashSet<string> cols = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            using (SqlCommand colCmd = new SqlCommand(
                "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = @TableName", con))
            {
                colCmd.Parameters.AddWithValue("@TableName", tableName);
                using (SqlDataReader rdr = colCmd.ExecuteReader())
                {
                    while (rdr.Read())
                    {
                        cols.Add(rdr.GetString(0));
                    }
                }
            }

            string idCol = cols.Contains("Id") ? "[Id]" : (cols.Contains("TeaId") ? "[TeaId]" : "0");
            string nameCol = cols.Contains("Name") ? "[Name]" : (cols.Contains("TeaName") ? "[TeaName]" : "''");
            string tagCol = cols.Contains("Tag") ? "[Tag]" : "''";
            string descCol = cols.Contains("Description") ? "[Description]" : "''";
            string priceCol = cols.Contains("Price") ? "[Price]" : "0";
            string newPriceCol = cols.Contains("New_Price") ? "[New_Price]" : (cols.Contains("NewPrice") ? "[NewPrice]" : "NULL");

            string imgCol = "''";
            if (cols.Contains("ImageUrl")) imgCol = "[ImageUrl]";
            else if (cols.Contains("Image")) imgCol = "[Image]";
            else if (cols.Contains("Img")) imgCol = "[Img]";
            else if (cols.Contains("Photo")) imgCol = "[Photo]";

            return $@"
                SELECT 
                    {idCol} AS Id, 
                    {nameCol} AS Name, 
                    {tagCol} AS Tag, 
                    {descCol} AS Description, 
                    {priceCol} AS Price, 
                    {newPriceCol} AS New_Price, 
                    {imgCol} AS ImageUrl, 
                    '{categoryLabel}' AS Category
                FROM dbo.[{tableName}]
                WHERE {nameCol} LIKE @SearchTerm";
        }

        protected string GetPriceHtml(object priceObj, object newPriceObj)
        {
            decimal price = priceObj != DBNull.Value ? Convert.ToDecimal(priceObj) : 0;
            decimal newPrice = newPriceObj != DBNull.Value ? Convert.ToDecimal(newPriceObj) : 0;

            if (newPrice > 0 && newPrice < price)
            {
                return $"<span class='current-price'>&#8377;{newPrice:0.00}</span><span class='old-price'>&#8377;{price:0.00}</span>";
            }
            return $"<span class='current-price'>&#8377;{price:0.00}</span>";
        }
    }
}