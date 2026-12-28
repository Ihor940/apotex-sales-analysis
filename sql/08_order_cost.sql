-- Sales and distribution cost per order (all suppliers).
SELECT s.order_id,
       SUM(s.rx_dollars) AS revenue,
       MAX(o.distribution_cost) AS distribution_cost
FROM sales s
JOIN order_info o ON o.order_id = s.order_id
GROUP BY s.order_id;
