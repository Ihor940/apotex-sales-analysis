-- Share of sales by supplier and fiscal year, with year-on-year growth.
WITH yearly AS (
  SELECT fiscal_year, drug_supplier, SUM(rx_dollars) AS revenue
  FROM sales
  GROUP BY fiscal_year, drug_supplier
)
SELECT fiscal_year,
       drug_supplier,
       ROUND(revenue) AS revenue,
       ROUND(100.0 * revenue / SUM(revenue) OVER (PARTITION BY fiscal_year), 1) AS share_pct,
       ROUND(100.0 * (revenue / LAG(revenue) OVER (
         PARTITION BY drug_supplier ORDER BY fiscal_year) - 1), 1) AS growth_pct
FROM yearly
ORDER BY drug_supplier, fiscal_year;
