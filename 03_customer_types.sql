-- Labels every customer-month as new, retained or reactivated, then counts each type per month.
-- new = first month ever, retained = also bought last month, reactivated = came back after a gap.

WITH customer_months AS (
    SELECT DISTINCT customer_id,
           DATE_TRUNC('month', invoice_date) AS month
    FROM online_retail_ii
    WHERE customer_id IS NOT NULL
      AND invoice NOT LIKE 'C%'
      AND DATE_TRUNC('month', invoice_date) < '2011-12-01'
),

previous_month AS (
    SELECT customer_id,
           month,
           LAG(month) OVER (PARTITION BY customer_id ORDER BY month) AS prev_month
    FROM customer_months
),

labelled AS (
    SELECT customer_id,
           month,
           prev_month,
           CASE
               WHEN prev_month IS NULL THEN 'new'
               WHEN prev_month = month - INTERVAL '1 month' THEN 'retained'
               ELSE 'reactivated'
           END AS customer_type
    FROM previous_month
)

SELECT month,
       SUM(CASE WHEN customer_type = 'new' THEN 1 ELSE 0 END) AS new_customers,
       SUM(CASE WHEN customer_type = 'retained' THEN 1 ELSE 0 END) AS retained,
       SUM(CASE WHEN customer_type = 'reactivated' THEN 1 ELSE 0 END) AS reactivated
FROM labelled
GROUP BY month
ORDER BY month;
