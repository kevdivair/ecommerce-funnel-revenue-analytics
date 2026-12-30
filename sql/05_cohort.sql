CREATE OR REPLACE VIEW ecommerce.vw_cohort_retention AS
WITH monthly AS (
    SELECT DISTINCT user_id, date_trunc('month', order_time)::date AS order_month
    FROM ecommerce.orders
),
first_order AS (
    SELECT user_id, MIN(order_month) AS cohort_month FROM monthly GROUP BY user_id
),
size AS (
    SELECT cohort_month, COUNT(*) AS cohort_size FROM first_order GROUP BY cohort_month
),
grid AS (
    SELECT s.cohort_month, s.cohort_size, n AS month_number
    FROM size s
    CROSS JOIN generate_series(0, 11) AS n
    WHERE s.cohort_month + make_interval(months => n) <= DATE '2026-11-01'
),
activity AS (
    SELECT f.cohort_month,
           ((EXTRACT(YEAR FROM m.order_month) - EXTRACT(YEAR FROM f.cohort_month)) * 12
            + EXTRACT(MONTH FROM m.order_month) - EXTRACT(MONTH FROM f.cohort_month))::int AS month_number,
           COUNT(*) AS active_users
    FROM monthly m JOIN first_order f USING (user_id)
    GROUP BY 1, 2
)
SELECT g.cohort_month,
       to_char(g.cohort_month, 'YYYY-MM') AS cohort_label,
       g.month_number,
       g.cohort_size,
       COALESCE(a.active_users, 0) AS active_users,
       ROUND(100.0 * COALESCE(a.active_users, 0) / g.cohort_size, 1) AS retention_pct
FROM grid g
LEFT JOIN activity a USING (cohort_month, month_number);

SELECT * FROM ecommerce.vw_cohort_retention ORDER BY cohort_month, month_number;
