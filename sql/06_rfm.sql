CREATE OR REPLACE VIEW ecommerce.vw_rfm AS
WITH base AS (
    SELECT user_id,
           DATE '2026-12-01' - MAX(order_time)::date AS recency_days,
           COUNT(*) AS frequency,
           SUM(total_amount) AS monetary
    FROM ecommerce.orders
    GROUP BY user_id
),
scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC, user_id) AS r_score,
           NTILE(5) OVER (ORDER BY frequency, monetary, user_id) AS f_score,
           NTILE(5) OVER (ORDER BY monetary, user_id) AS m_score
    FROM base
)
SELECT *,
       CASE
           WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
           WHEN r_score >= 3 AND f_score >= 4 THEN 'Loyal'
           WHEN r_score <= 2 AND f_score >= 3 AND frequency >= 2 THEN 'At-Risk'
           WHEN r_score <= 2 THEN 'Hibernating'
           WHEN r_score >= 4 AND f_score <= 2 THEN 'New / Recent'
           ELSE 'Need Attention'
       END AS segment
FROM scored;

SELECT segment,
       COUNT(*) AS customers,
       SUM(monetary) AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_pct
FROM ecommerce.vw_rfm
GROUP BY segment
ORDER BY revenue DESC;
