-- Apotex margin by market segment.
SELECT market_segment,
       ROUND(SUM(rx_dollars)) AS revenue,
       ROUND(SUM(rx_profit))  AS profit,
       ROUND(100.0 * SUM(rx_profit) / SUM(rx_dollars), 1) AS margin_pct
FROM sales
WHERE drug_supplier = 'Apotex'
GROUP BY market_segment
ORDER BY margin_pct;
