-- Apotex share and margin in each region.
SELECT dispensed_region AS region,
       ROUND(SUM(rx_dollars)) AS market_revenue,
       ROUND(100.0 * SUM(CASE WHEN drug_supplier = 'Apotex' THEN rx_dollars ELSE 0 END)
             / SUM(rx_dollars), 1) AS apotex_share_pct,
       ROUND(100.0 * SUM(CASE WHEN drug_supplier = 'Apotex' THEN rx_profit ELSE 0 END)
             / SUM(CASE WHEN drug_supplier = 'Apotex' THEN rx_dollars ELSE 0 END), 1) AS apotex_margin_pct
FROM sales
GROUP BY dispensed_region
ORDER BY market_revenue DESC;
