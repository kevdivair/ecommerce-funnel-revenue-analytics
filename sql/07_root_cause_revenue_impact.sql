WITH s AS (
    SELECT f.paid, f.device, f.payment_method, u.city, u.channel, p.category,
           f.session_date >= DATE '2026-08-01' AS is_after
    FROM ecommerce.vw_fact_sessions f
    JOIN ecommerce.vw_dim_user u USING (user_id)
    JOIN ecommerce.vw_dim_product p USING (product_id)
    WHERE f.checked_out = 1
)
SELECT d.dimension, d.segment,
       ROUND(100.0 * AVG(paid) FILTER (WHERE NOT is_after), 1) AS before_pct,
       ROUND(100.0 * AVG(paid) FILTER (WHERE is_after), 1)     AS is_after_pct,
       ROUND(100.0 * (AVG(paid) FILTER (WHERE is_after)
                    - AVG(paid) FILTER (WHERE NOT is_after)), 1) AS diff_points
FROM s
CROSS JOIN LATERAL (VALUES
    ('device', s.device),
    ('device + method', s.device || ' | ' || s.payment_method),
    ('city', s.city),
    ('channel', s.channel),
    ('category', s.category)
) AS d(dimension, segment)
GROUP BY d.dimension, d.segment
ORDER BY diff_points;

CREATE OR REPLACE VIEW ecommerce.vw_revenue_impact AS
WITH s AS (
    SELECT f.device, f.payment_method, f.paid, o.total_amount,
           f.session_date >= DATE '2026-08-01' AS is_after
    FROM ecommerce.vw_fact_sessions f
    LEFT JOIN ecommerce.orders o USING (session_id)
    WHERE f.checked_out = 1
),
a AS (
    SELECT device, payment_method,
           AVG(paid) FILTER (WHERE NOT is_after) AS baseline_rate,
           AVG(paid) FILTER (WHERE is_after)     AS actual_rate,
           COUNT(*) FILTER (WHERE is_after)      AS checkouts,
           SUM(paid) FILTER (WHERE is_after)     AS paid_orders,
           AVG(total_amount) FILTER (WHERE is_after) AS aov
    FROM s
    GROUP BY device, payment_method
)
SELECT device, payment_method,
       ROUND(100 * baseline_rate, 1) AS baseline_pct,
       ROUND(100 * actual_rate, 1)   AS actual_pct,
       checkouts, paid_orders,
       ROUND(checkouts * baseline_rate - paid_orders)         AS lost_orders,
       ROUND(aov)                                             AS aov,
       ROUND((checkouts * baseline_rate - paid_orders) * aov) AS lost_revenue
FROM a;

SELECT * FROM ecommerce.vw_revenue_impact ORDER BY lost_revenue DESC;
