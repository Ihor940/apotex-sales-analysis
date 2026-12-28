-- Apotex profit by dosage form.
SELECT drug_dosage_form AS dosage_form,
       ROUND(SUM(rx_dollars)) AS revenue,
       ROUND(SUM(rx_profit))  AS profit,
       ROUND(100.0 * SUM(rx_profit) / SUM(rx_dollars), 1) AS margin_pct
FROM sales
WHERE drug_supplier = 'Apotex'
GROUP BY drug_dosage_form
ORDER BY profit;
