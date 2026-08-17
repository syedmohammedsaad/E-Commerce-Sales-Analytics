USE olist_ecommerce_analytics;


-- ============================================================
-- POWER BI VIEW: EXECUTIVE KPIs
-- ============================================================

CREATE OR REPLACE VIEW vw_executive_kpis AS
    SELECT 
        (SELECT 
                COUNT(*)
            FROM
                orders) AS total_orders,
        (SELECT 
                COUNT(DISTINCT customer_unique_id)
            FROM
                customers) AS total_customers,
        (SELECT 
                COUNT(*)
            FROM
                products) AS total_products,
        (SELECT 
                COUNT(DISTINCT seller_id)
            FROM
                order_items) AS total_sellers,
        (SELECT 
                ROUND(SUM(price), 2)
            FROM
                order_items) AS total_revenue,
        (SELECT 
                ROUND(SUM(freight_value), 2)
            FROM
                order_items) AS total_freight,
        (SELECT 
                ROUND(SUM(price + freight_value), 2)
            FROM
                order_items) AS total_sales_value;
    
-- ============================================================
-- VALIDATION: EXECUTIVE KPI VIEW
-- ============================================================

SELECT *
FROM vw_executive_kpis;

-- ============================================================
-- POWER BI VIEW: MONTHLY SALES PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_monthly_sales AS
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
-- VALIDATION: MONTHLY SALES VIEW
-- ============================================================

SELECT *
FROM vw_monthly_sales;

-- ============================================================
-- POWER BI VIEW: CATEGORY PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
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
        p.product_category_name,
        'unknown'
    );
    
-- ============================================================
-- VALIDATION: CATEGORY PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_category_performance
ORDER BY revenue DESC;

-- ============================================================
-- POWER BI VIEW: DELIVERY PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_delivery_performance AS
SELECT
    COUNT(*) AS delivered_orders,

    SUM(
        order_delivered_customer_date <= order_estimated_delivery_date
    ) AS on_time_orders,

    SUM(
        order_delivered_customer_date > order_estimated_delivery_date
    ) AS late_orders,

    ROUND(
        100 * SUM(
            order_delivered_customer_date <= order_estimated_delivery_date
        ) / COUNT(*),
        2
    ) AS on_time_delivery_pct,

    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ),
        2
    ) AS avg_delivery_days

FROM orders
WHERE order_delivered_customer_date IS NOT NULL;

-- ============================================================
-- VALIDATION: DELIVERY PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_delivery_performance;

-- ============================================================
-- POWER BI VIEW: PAYMENT PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_payment_performance AS
SELECT
    payment_type,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM payments
GROUP BY payment_type;

-- ============================================================
-- VALIDATION: PAYMENT PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_payment_performance
ORDER BY total_payment_value DESC;

-- ============================================================
-- POWER BI VIEW: REVIEW PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_review_performance AS
SELECT
    review_score,
    COUNT(*) AS review_count,
    ROUND(
        100 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS review_share_pct
FROM reviews
GROUP BY review_score;

-- ============================================================
-- VALIDATION: REVIEW PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_review_performance
ORDER BY review_score;

-- ============================================================
-- POWER BI VIEW: SELLER PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_seller_performance AS
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM order_items oi
GROUP BY oi.seller_id;

-- ============================================================
-- VALIDATION: SELLER PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_seller_performance
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================================
-- POWER BI VIEW: CUSTOMER RETENTION
-- ============================================================

CREATE OR REPLACE VIEW vw_customer_retention AS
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
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) customer_orders
GROUP BY
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END;
    
-- ============================================================
-- VALIDATION: CUSTOMER RETENTION VIEW
-- ============================================================

SELECT *
FROM vw_customer_retention;

-- ============================================================
-- POWER BI VIEW: CUSTOMER GEOGRAPHIC PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_customer_geography AS
SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    COUNT(DISTINCT customer_city) AS total_cities
FROM customers
GROUP BY customer_state;

-- ============================================================
-- VALIDATION: CUSTOMER GEOGRAPHIC VIEW
-- ============================================================

SELECT *
FROM vw_customer_geography
ORDER BY total_customers DESC;

-- ============================================================
-- POWER BI VIEW: PRODUCT PERFORMANCE
-- ============================================================

CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(*) AS items_sold,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    );
    
-- ============================================================
-- VALIDATION: PRODUCT PERFORMANCE VIEW
-- ============================================================

SELECT *
FROM vw_product_performance
ORDER BY revenue DESC
LIMIT 10;

-- ============================================================
-- POWER BI VIEW: MONTHLY REVENUE GROWTH
-- ============================================================

CREATE OR REPLACE VIEW vw_monthly_revenue_growth AS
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
    LAG(revenue) OVER (
        ORDER BY sales_month
    ) AS previous_month_revenue,
    ROUND(
        100 * (
            revenue -
            LAG(revenue) OVER (
                ORDER BY sales_month
            )
        ) /
        NULLIF(
            LAG(revenue) OVER (
                ORDER BY sales_month
            ),
            0
        ),
        2
    ) AS revenue_growth_pct
FROM monthly_sales;

-- ============================================================
-- VALIDATION: MONTHLY REVENUE GROWTH VIEW
-- ============================================================

SELECT *
FROM vw_monthly_revenue_growth
ORDER BY sales_month;