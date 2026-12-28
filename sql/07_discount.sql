-- Apotex margin by discount band.
SELECT CASE WHEN discount < 0.035 THEN '0-3%'
            WHEN discount < 0.065 THEN '4-6%'
            ELSE '7% and over' END AS discount_band,
       COUNT(*) AS order_lines,
       ROUND(SUM(rx_dollars)) AS revenue,
       ROUND(100.0 * SUM(rx_profit) / SUM(rx_dollars), 1) AS margin_pct
FROM sales
WHERE drug_supplier = 'Apotex'
GROUP BY discount_band
ORDER BY discount_band;
