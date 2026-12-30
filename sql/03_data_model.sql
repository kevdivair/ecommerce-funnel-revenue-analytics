CREATE OR REPLACE VIEW ecommerce.vw_events_clean AS
SELECT DISTINCT ON (event_id)
       event_id, session_id, user_id, product_id, event_type, event_time, device,
       NULLIF(payment_method, '') AS payment_method
FROM ecommerce.events
ORDER BY event_id, event_time;

CREATE OR REPLACE VIEW ecommerce.vw_fact_sessions AS
SELECT e.session_id,
       e.user_id,
       MIN(e.event_time)::date AS session_date,
       e.device,
       e.product_id,
       MAX(e.payment_method) AS payment_method,
       MAX((e.event_type = 'view_product')::int)    AS viewed,
       MAX((e.event_type = 'add_to_cart')::int)     AS added_to_cart,
       MAX((e.event_type = 'checkout')::int)        AS checked_out,
       MAX((e.event_type = 'payment_success')::int) AS paid
FROM ecommerce.vw_events_clean e
GROUP BY e.session_id, e.user_id, e.device, e.product_id;

CREATE OR REPLACE VIEW ecommerce.vw_dim_product AS
SELECT product_id, product_name, category, price
FROM ecommerce.products;

CREATE OR REPLACE VIEW ecommerce.vw_fact_orders AS
SELECT order_id, user_id, order_time::date AS order_date, total_amount
FROM ecommerce.orders;

CREATE OR REPLACE VIEW ecommerce.vw_dim_user AS
SELECT user_id, signup_date, device, channel, city
FROM ecommerce.users;

CREATE OR REPLACE VIEW ecommerce.vw_dim_date AS
SELECT d::date AS date_day,
       date_trunc('month', d)::date AS month_start,
       to_char(d, 'YYYY-MM') AS year_month
FROM generate_series(DATE '2025-12-01', DATE '2026-11-30', INTERVAL '1 day') AS d;
