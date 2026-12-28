-- Revenue before and after each join: only the view should match the source.
SELECT 'source table' AS version, COUNT(*) AS n_rows, ROUND(SUM(rx_dollars)) AS revenue FROM rx
UNION ALL
SELECT 'direct join', COUNT(*), ROUND(SUM(rx.rx_dollars))
FROM rx JOIN distribution d ON d.order_id = rx.order_id
UNION ALL
SELECT 'sales view', COUNT(*), ROUND(SUM(rx_dollars)) FROM sales;
