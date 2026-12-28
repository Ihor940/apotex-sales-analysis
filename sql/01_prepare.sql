-- One row per order from the distribution table.
-- rx and distribution both hold several rows per order, so joining them
-- directly repeats sales rows and inflates revenue.
CREATE VIEW order_info AS
SELECT order_id,
       MIN(order_date)         AS order_date,
       SUM(distribution_costs) AS distribution_cost
FROM distribution
GROUP BY order_id;

-- Fiscal year runs March to February, named after the year it ends in.
CREATE VIEW sales AS
SELECT rx.*,
       o.order_date,
       CAST(strftime('%Y', o.order_date) AS INTEGER)
         + (CAST(strftime('%m', o.order_date) AS INTEGER) >= 3) AS fiscal_year
FROM rx
JOIN order_info o ON o.order_id = rx.order_id;
