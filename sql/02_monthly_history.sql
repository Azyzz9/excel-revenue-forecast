-- Monthly active customers, orders and revenue, Dec 2009 - Nov 2011 (24 rows).
-- Excludes rows with no customer, cancellations, and the incomplete December 2011.

SELECT DATE_TRUNC('month', invoice_date) AS month,
       COUNT(DISTINCT customer_id) AS active_customers,
       COUNT(DISTINCT invoice) AS total_orders,
       SUM(price * quantity) AS revenue
FROM online_retail_ii
WHERE customer_id IS NOT NULL
  AND invoice NOT LIKE 'C%'
  AND DATE_TRUNC('month', invoice_date) < '2011-12-01'
GROUP BY month
ORDER BY month;
