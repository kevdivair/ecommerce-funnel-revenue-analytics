CREATE OR REPLACE VIEW ecommerce.vw_funnel_monthly AS
SELECT date_trunc('month', session_date)::date AS month_start,
       device,
       SUM(viewed)        AS view_product,
       SUM(added_to_cart) AS add_to_cart,
       SUM(checked_out)   AS checkout,
       SUM(paid)          AS payment_success,
       ROUND(100.0 * SUM(added_to_cart) / NULLIF(SUM(viewed), 0), 1)      AS view_to_cart_pct,
       ROUND(100.0 * SUM(checked_out) / NULLIF(SUM(added_to_cart), 0), 1) AS cart_to_checkout_pct,
       ROUND(100.0 * SUM(paid) / NULLIF(SUM(checked_out), 0), 1)          AS checkout_to_paid_pct
FROM ecommerce.vw_fact_sessions
GROUP BY 1, 2;

SELECT * FROM ecommerce.vw_funnel_monthly ORDER BY month_start, device;

SELECT category,
       SUM(viewed) AS view_product, SUM(added_to_cart) AS add_to_cart,
       SUM(checked_out) AS checkout, SUM(paid) AS payment_success,
       ROUND(100.0 * SUM(paid) / NULLIF(SUM(viewed), 0), 1) AS conversion_pct
FROM ecommerce.vw_fact_sessions
JOIN ecommerce.vw_dim_product USING (product_id)
GROUP BY category
ORDER BY conversion_pct DESC;
