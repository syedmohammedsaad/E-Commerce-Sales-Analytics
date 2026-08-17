USE olist_ecommerce_analytics;


-- ============================================================
-- BUSINESS ANALYSIS: EXECUTIVE SALES KPIs
-- ============================================================

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT oi.product_id) AS total_products_sold,
    COUNT(DISTINCT oi.seller_id) AS total_sellers,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales_value,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id;
    
-- ============================================================
-- BUSINESS ANALYSIS: MONTHLY REVENUE AND ORDER TREND
-- ============================================================

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_sales_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_purchase_timestamp IS NOT NULL
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;

-- ============================================================
-- BUSINESS ANALYSIS: MONTHLY REVENUE GROWTH
-- ============================================================

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_purchase_timestamp IS NOT NULL
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    sales_month,
    revenue,
    LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue,
    ROUND(
        100 * (
            revenue - LAG(revenue) OVER (ORDER BY sales_month)
        ) / NULLIF(
            LAG(revenue) OVER (ORDER BY sales_month),
            0
        ),
        2
    ) AS revenue_growth_pct
FROM monthly_sales
ORDER BY sales_month;

-- ============================================================
-- BUSINESS ANALYSIS: CATEGORY PERFORMANCE
-- ============================================================

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT oi.order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS: CATEGORY REVENUE SHARE
-- ============================================================

WITH category_sales AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name
        ) AS category,
        SUM(oi.price) AS revenue
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name
        )
)

SELECT
    category,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        100 * revenue / SUM(revenue) OVER (),
        2
    ) AS revenue_share_pct
FROM category_sales
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS: TOP 10 PRODUCTS BY REVENUE
-- ============================================================

SELECT
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(*) AS items_sold,
    ROUND(AVG(oi.price), 2) AS avg_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )
ORDER BY revenue DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMER VALUE ANALYSIS
-- ============================================================

SELECT
    o.customer_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_spend,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.customer_id
ORDER BY total_spend DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMER PURCHASE FREQUENCY
-- ============================================================

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count,
    ROUND(
        100 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_share_pct
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
) customer_orders
GROUP BY
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END
ORDER BY customer_count DESC;

-- ============================================================
-- BUSINESS ANALYSIS: TOP CUSTOMERS BY SPENDING
-- ============================================================

SELECT
    c.customer_unique_id,
    ROUND(SUM(oi.price), 2) AS total_spend
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spend DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS: SELLER PERFORMANCE
-- ============================================================

SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS: TOP 10 SELLERS BY REVENUE
-- ============================================================

SELECT
    oi.seller_id,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS: PAYMENT METHOD PERFORMANCE
-- ============================================================

SELECT
    payment_type,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;

-- ============================================================
-- BUSINESS ANALYSIS: PAYMENT INSTALLMENT ANALYSIS
-- ============================================================

SELECT
    payment_installments,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM payments
WHERE payment_installments IS NOT NULL
GROUP BY payment_installments
ORDER BY payment_installments;

-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMER REVIEW ANALYSIS
-- ============================================================

SELECT
    review_score,
    COUNT(*) AS review_count,
    ROUND(
        100 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS review_share_pct
FROM reviews
GROUP BY review_score
ORDER BY review_score;

-- ============================================================
-- BUSINESS ANALYSIS: REVIEW SCORE BY PRODUCT CATEGORY
-- ============================================================

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    ) AS category,
    COUNT(r.review_id) AS review_count,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM reviews r
JOIN order_items oi
    ON r.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name
    )
HAVING COUNT(r.review_id) >= 50
ORDER BY avg_review_score DESC;

-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMER DISTRIBUTION BY STATE
-- ============================================================

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    COUNT(DISTINCT customer_id) AS total_customer_records
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;

-- ============================================================
-- BUSINESS ANALYSIS: REVENUE BY CUSTOMER STATE
-- ============================================================

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS: REVENUE SHARE BY CUSTOMER STATE
-- ============================================================

WITH state_sales AS (
    SELECT
        c.customer_state,
        SUM(oi.price) AS revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_state
)

SELECT
    customer_state,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        100 * revenue / SUM(revenue) OVER (),
        2
    ) AS revenue_share_pct
FROM state_sales
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS: ORDER STATUS PERFORMANCE
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        100 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS order_share_pct
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- ============================================================
-- BUSINESS ANALYSIS: DELIVERY PERFORMANCE BY ORDER STATUS
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_delivered_customer_date IS NOT NULL) AS delivered_orders,
    SUM(
        order_delivered_customer_date IS NOT NULL
        AND order_delivered_customer_date <= order_estimated_delivery_date
    ) AS on_time_orders,
    SUM(
        order_delivered_customer_date IS NOT NULL
        AND order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- ============================================================
-- BUSINESS ANALYSIS: FINAL EXECUTIVE KPI SUMMARY
-- ============================================================

SELECT
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM products) AS total_products,
    (SELECT COUNT(DISTINCT seller_id) FROM order_items) AS total_sellers,
    (SELECT ROUND(SUM(price), 2) FROM order_items) AS total_revenue,
    (SELECT ROUND(SUM(freight_value), 2) FROM order_items) AS total_freight,
    (SELECT ROUND(SUM(price + freight_value), 2) FROM order_items) AS total_sales_value;
