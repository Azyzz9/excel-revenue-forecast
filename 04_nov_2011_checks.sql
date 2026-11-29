-- Hand checks for November 2011, used to verify 03_customer_types.sql with a second method.
-- Expected: 192 new, 1,364 Oct active, 622 retained (Oct AND Nov), revenue 1,161,817.38.

-- New customers in Nov 2011 (first ever order in that month)
WITH first_orders AS (
    SELECT customer_id,
           MIN(invoice_date) AS first_order
    FROM online_retail_ii
    WHERE customer_id IS NOT NULL
      AND invoice NOT LIKE 'C%'
    GROUP BY customer_id
)
SELECT COUNT(DISTINCT customer_id) AS new_customers
FROM first_orders
WHERE first_order >= '2011-11-01'
  AND first_order < '2011-12-01';

-- Active customers in Oct 2011
SELECT COUNT(DISTINCT customer_id) AS oct_active_customers
FROM online_retail_ii
WHERE customer_id IS NOT NULL
  AND invoice_date >= '2011-10-01'
  AND invoice_date < '2011-11-01'
  AND invoice NOT LIKE 'C%';

-- Revenue in Nov 2011
SELECT SUM(price * quantity) AS revenue
FROM online_retail_ii
WHERE customer_id IS NOT NULL
  AND invoice_date >= '2011-11-01'
  AND invoice_date < '2011-12-01'
  AND invoice NOT LIKE 'C%';

-- Retained: customers who bought in BOTH Oct and Nov 2011
WITH oct_cus AS (
    SELECT DISTINCT customer_id
    FROM online_retail_ii
    WHERE customer_id IS NOT NULL
      AND invoice_date >= '2011-10-01'
      AND invoice_date < '2011-11-01'
      AND invoice NOT LIKE 'C%'
),
nov_cus AS (
    SELECT DISTINCT customer_id
    FROM online_retail_ii
    WHERE customer_id IS NOT NULL
      AND invoice_date >= '2011-11-01'
      AND invoice_date < '2011-12-01'
      AND invoice NOT LIKE 'C%'
)
SELECT COUNT(*) AS retained
FROM nov_cus
INNER JOIN oct_cus ON oct_cus.customer_id = nov_cus.customer_id;
