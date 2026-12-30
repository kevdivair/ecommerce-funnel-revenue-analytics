SELECT 'duplicate events' AS check_name,
       COUNT(*) - COUNT(DISTINCT event_id) AS issue_count
FROM ecommerce.events
UNION ALL
SELECT 'events with empty columns', COUNT(*)
FROM ecommerce.events
WHERE event_id IS NULL OR session_id IS NULL OR user_id IS NULL
   OR product_id IS NULL OR event_type IS NULL OR event_time IS NULL
UNION ALL
SELECT 'events without valid user/product', COUNT(*)
FROM ecommerce.events e
LEFT JOIN ecommerce.users u USING (user_id)
LEFT JOIN ecommerce.products p USING (product_id)
WHERE u.user_id IS NULL OR p.product_id IS NULL
UNION ALL
SELECT 'order total differs from items', COUNT(*)
FROM ecommerce.orders o
LEFT JOIN (SELECT order_id, SUM(quantity * unit_price) AS total
           FROM ecommerce.order_items GROUP BY order_id) i USING (order_id)
WHERE o.total_amount IS DISTINCT FROM i.total
UNION ALL
SELECT 'orders without payment_success event', COUNT(*)
FROM ecommerce.orders o
WHERE NOT EXISTS (SELECT 1 FROM ecommerce.events e
                  WHERE e.session_id = o.session_id AND e.event_type = 'payment_success')
UNION ALL
SELECT 'payment_success without order', COUNT(*)
FROM ecommerce.events e
WHERE e.event_type = 'payment_success'
  AND NOT EXISTS (SELECT 1 FROM ecommerce.orders o WHERE o.session_id = e.session_id)
UNION ALL
SELECT 'wrong funnel time order', COUNT(*)
FROM (SELECT session_id,
             MIN(event_time) FILTER (WHERE event_type = 'view_product')    AS v,
             MIN(event_time) FILTER (WHERE event_type = 'add_to_cart')     AS c,
             MIN(event_time) FILTER (WHERE event_type = 'checkout')        AS k,
             MIN(event_time) FILTER (WHERE event_type = 'payment_success') AS p
      FROM ecommerce.events GROUP BY session_id) s
WHERE c < v OR k < c OR p < k
UNION ALL
SELECT 'checkout/payment without payment method', COUNT(*)
FROM ecommerce.events
WHERE event_type IN ('checkout', 'payment_success') AND NULLIF(payment_method, '') IS NULL;
