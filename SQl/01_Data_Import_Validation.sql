-- ============================================================
-- DATABASE SELECTION
-- ============================================================

USE olist_ecommerce_analytics;


-- ============================================================
-- TABLE CREATION: ORDERS
-- ============================================================

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);


-- ============================================================
-- DATA STRUCTURE CHECK: ORDERS
-- ============================================================

DESCRIBE orders;


-- ============================================================
-- DATA VALIDATION: CURRENT ORDER ROW COUNT
-- ============================================================

SELECT COUNT(*) AS current_rows
FROM orders;


-- ============================================================
-- DATA CLEANUP: CLEAR ORDERS TABLE
-- ============================================================

TRUNCATE TABLE orders;


-- ============================================================
-- DATA VALIDATION: VERIFY ORDERS TABLE IS EMPTY
-- ============================================================

SELECT COUNT(*) AS current_rows
FROM orders;


-- ============================================================
-- STAGING TABLE CREATION: RAW ORDERS
-- ============================================================

CREATE TABLE orders_raw (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp VARCHAR(50),
    order_approved_at VARCHAR(50),
    order_delivered_carrier_date VARCHAR(50),
    order_delivered_customer_date VARCHAR(50),
    order_estimated_delivery_date VARCHAR(50)
);


-- ============================================================
-- DATABASE SELECTION
-- ============================================================

USE olist_ecommerce_analytics;


-- ============================================================
-- DATA CLEANUP: CLEAR ORDERS TABLE BEFORE IMPORT
-- ============================================================

TRUNCATE TABLE orders;


-- ============================================================
-- MYSQL CONFIGURATION: ENABLE LOCAL FILE IMPORT
-- ============================================================

SET GLOBAL local_infile = 1;


-- ============================================================
-- CONFIGURATION VALIDATION: LOCAL INFILE
-- ============================================================

SHOW VARIABLES LIKE 'local_infile';


-- ============================================================
-- DATA IMPORT: ORDERS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    @purchase_date,
    @approved_date,
    @carrier_date,
    @customer_date,
    @estimated_date
)
SET
    order_purchase_timestamp = STR_TO_DATE(NULLIF(@purchase_date, ''), '%Y-%m-%d %H:%i:%s'),
    order_approved_at = STR_TO_DATE(NULLIF(@approved_date, ''), '%Y-%m-%d %H:%i:%s'),
    order_delivered_carrier_date = STR_TO_DATE(NULLIF(@carrier_date, ''), '%Y-%m-%d %H:%i:%s'),
    order_delivered_customer_date = STR_TO_DATE(NULLIF(@customer_date, ''), '%Y-%m-%d %H:%i:%s'),
    order_estimated_delivery_date = STR_TO_DATE(NULLIF(@estimated_date, ''), '%Y-%m-%d %H:%i:%s');


-- ============================================================
-- DATA VALIDATION: TOTAL ORDERS
-- ============================================================

SELECT COUNT(*) AS total_orders
FROM orders;


-- ============================================================
-- DATA VALIDATION: SAMPLE ORDER RECORDS
-- ============================================================

SELECT *
FROM orders
LIMIT 10;


-- ============================================================
-- BUSINESS ANALYSIS: ORDER STATUS DISTRIBUTION
-- ============================================================

SELECT 
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;


-- ============================================================
-- DATA QUALITY: MISSING ORDER DATES
-- ============================================================

SELECT
    COUNT(*) AS total_orders,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date,
    SUM(order_approved_at IS NULL) AS missing_approved_date,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_customer_delivery_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_delivery_date
FROM orders;


-- ============================================================
-- DATA QUALITY: DUPLICATE ORDER IDS
-- ============================================================

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- ============================================================
-- DATA QUALITY: INVALID PURCHASE TO DELIVERY DATES
-- ============================================================

SELECT
    COUNT(*) AS invalid_delivery_dates
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_purchase_timestamp;


-- ============================================================
-- DATA QUALITY: INVALID CARRIER TO CUSTOMER DELIVERY DATES
-- ============================================================

SELECT
    COUNT(*) AS invalid_carrier_delivery_dates
FROM orders
WHERE order_delivered_carrier_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_delivered_carrier_date;


-- ============================================================
-- DATA QUALITY: IDENTIFY INVALID DELIVERY RECORDS
-- ============================================================

SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM orders
WHERE order_delivered_carrier_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_delivered_carrier_date;


-- ============================================================
-- DATA QUALITY: PURCHASE TO DELIVERY VALIDATION
-- ============================================================

SELECT
    COUNT(*) AS invalid_purchase_delivery_dates
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_purchase_timestamp;


-- ============================================================
-- BUSINESS ANALYSIS: AVERAGE DELIVERY TIME
-- ============================================================

SELECT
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
WHERE order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date >= order_purchase_timestamp;


-- ============================================================
-- BUSINESS ANALYSIS: ON-TIME DELIVERY PERFORMANCE
-- ============================================================

SELECT
    COUNT(*) AS delivered_orders,
    SUM(
        order_delivered_customer_date <= order_estimated_delivery_date
    ) AS on_time_orders,
    ROUND(
        100 * SUM(
            order_delivered_customer_date <= order_estimated_delivery_date
        ) / COUNT(*),
        2
    ) AS on_time_delivery_pct
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;


-- ============================================================
-- BUSINESS ANALYSIS: LATE DELIVERY PERFORMANCE
-- ============================================================

SELECT
    COUNT(*) AS late_orders,
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_estimated_delivery_date
            )
        ),
        2
    ) AS avg_delay_days,
    MAX(
        DATEDIFF(
            order_delivered_customer_date,
            order_estimated_delivery_date
        )
    ) AS max_delay_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date > order_estimated_delivery_date;


-- ============================================================
-- BUSINESS ANALYSIS: DELIVERY KPI RECONCILIATION
-- ============================================================

SELECT
    COUNT(*) AS delivered_orders,
    SUM(order_delivered_customer_date <= order_estimated_delivery_date) AS on_time_orders,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_orders,
    SUM(
        order_delivered_customer_date IS NOT NULL
        AND order_estimated_delivery_date IS NULL
    ) AS missing_estimate
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;


-- ============================================================
-- TABLE CREATION: ORDER ITEMS
-- ============================================================

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);


-- ============================================================
-- DATA STRUCTURE CHECK: ORDER ITEMS
-- ============================================================

DESCRIBE order_items;


-- ============================================================
-- DATA CLEANUP: CLEAR ORDER ITEMS TABLE
-- ============================================================

TRUNCATE TABLE order_items;


-- ============================================================
-- DATA IMPORT: ORDER ITEMS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/order_items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    @shipping_limit_date,
    price,
    freight_value
)
SET
    shipping_limit_date =
        STR_TO_DATE(
            NULLIF(@shipping_limit_date, ''),
            '%Y-%m-%d %H:%i:%s'
        );


-- ============================================================
-- DATA VALIDATION: TOTAL ORDER ITEMS
-- ============================================================

SELECT COUNT(*) AS total_order_items
FROM order_items;


-- ============================================================
-- DATA VALIDATION: SAMPLE ORDER ITEMS
-- ============================================================

SELECT *
FROM order_items
LIMIT 10;


-- ============================================================
-- BUSINESS ANALYSIS: REVENUE AND FREIGHT KPIs
-- ============================================================

SELECT
    ROUND(SUM(price), 2) AS total_revenue,
    ROUND(SUM(freight_value), 2) AS total_freight,
    ROUND(SUM(price + freight_value), 2) AS total_sales_value,
    ROUND(AVG(price), 2) AS avg_item_price
FROM order_items;


-- ============================================================
-- BUSINESS ANALYSIS: MONTHLY REVENUE TREND
-- ============================================================

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- DATA STRUCTURE CHECK: PRODUCTS
-- ============================================================

DESCRIBE products;


-- ============================================================
-- DATA CLEANUP: CLEAR PRODUCTS TABLE
-- ============================================================

TRUNCATE TABLE products;


-- ============================================================
-- DATA IMPORT: PRODUCTS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    product_name_length,
    product_description_length,
    product_photos_qty,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
);


-- ============================================================
-- DATA VALIDATION: TOTAL PRODUCTS
-- ============================================================

SELECT COUNT(*) AS total_products
FROM products;


-- ============================================================
-- DATA VALIDATION: SAMPLE PRODUCTS
-- ============================================================

SELECT *
FROM products
LIMIT 10;


-- ============================================================
-- TABLE CREATION: CATEGORY TRANSLATION
-- ============================================================

CREATE TABLE category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);


-- ============================================================
-- DATA STRUCTURE CHECK: CATEGORY TRANSLATION
-- ============================================================

DESCRIBE category_translation;


-- ============================================================
-- DATA CLEANUP: CLEAR CATEGORY TRANSLATION TABLE
-- ============================================================

TRUNCATE TABLE category_translation;


-- ============================================================
-- DATA IMPORT: CATEGORY TRANSLATION
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/category_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);


-- ============================================================
-- DATA VALIDATION: TOTAL CATEGORY MAPPINGS
-- ============================================================

SELECT COUNT(*) AS total_categories
FROM category_translation;


-- ============================================================
-- DATA VALIDATION: SAMPLE CATEGORY TRANSLATIONS
-- ============================================================

SELECT *
FROM category_translation
LIMIT 10;


-- ============================================================
-- DATA QUALITY: DUPLICATE CATEGORY MAPPINGS
-- ============================================================

SELECT
    product_category_name,
    product_category_name_english,
    COUNT(*) AS duplicate_count
FROM category_translation
GROUP BY
    product_category_name,
    product_category_name_english
HAVING COUNT(*) > 1;


-- ============================================================
-- DATA CLEANUP: REMOVE DUPLICATE CATEGORY IMPORT
-- ============================================================

TRUNCATE TABLE category_translation;


-- ============================================================
-- DATA IMPORT: CATEGORY TRANSLATION - FINAL IMPORT
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/category_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_category_name,
    product_category_name_english
);


-- ============================================================
-- DATA VALIDATION: FINAL CATEGORY COUNT
-- ============================================================

SELECT COUNT(*) AS total_categories
FROM category_translation;


-- ============================================================
-- DATA VALIDATION: FINAL CATEGORY TRANSLATIONS
-- ============================================================

SELECT *
FROM category_translation;

-- ============================================================
-- BUSINESS ANALYSIS 1: REVENUE BY PRODUCT CATEGORY
-- ============================================================

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    COUNT(DISTINCT oi.order_id) AS orders,
    COUNT(*) AS items_sold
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
    )
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS 2: CATEGORY REVENUE SHARE
-- ============================================================

SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(
        100 * SUM(oi.price) /
        (SELECT SUM(price) FROM order_items),
        2
    ) AS revenue_share_pct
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
    )
ORDER BY revenue DESC;

-- ============================================================
-- BUSINESS ANALYSIS 3: TOP 10 PRODUCTS BY REVENUE
-- ============================================================

SELECT
    oi.product_id,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'unknown'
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
        p.product_category_name,
        'unknown'
    )
ORDER BY revenue DESC
LIMIT 10;

-- ============================================================
-- BUSINESS ANALYSIS 4: CUSTOMER REVENUE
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
-- DATA VALIDATION: CUSTOMER TABLE
-- ============================================================

DESCRIBE customers;

-- ============================================================
-- TABLE CREATION: CUSTOMERS
-- ============================================================

CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

-- ============================================================
-- DATA STRUCTURE CHECK: CUSTOMERS
-- ============================================================

DESCRIBE customers;


-- ============================================================
-- DATA CLEANUP: CLEAR CUSTOMERS TABLE
-- ============================================================

TRUNCATE TABLE customers;


-- ============================================================
-- DATA IMPORT: CUSTOMERS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);


-- ============================================================
-- DATA VALIDATION: TOTAL CUSTOMERS
-- ============================================================

SELECT COUNT(*) AS total_customers
FROM customers;


-- ============================================================
-- DATA VALIDATION: SAMPLE CUSTOMER RECORDS
-- ============================================================

SELECT *
FROM customers
LIMIT 10;


-- ============================================================
-- DATA QUALITY: MISSING CUSTOMER VALUES
-- ============================================================

SELECT
    COUNT(*) AS total_customers,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_unique_id IS NULL) AS missing_unique_id,
    SUM(customer_city IS NULL) AS missing_city,
    SUM(customer_state IS NULL) AS missing_state
FROM customers;


-- ============================================================
-- DATA QUALITY: DUPLICATE CUSTOMER IDS
-- ============================================================

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMERS BY STATE
-- ============================================================

SELECT
    customer_state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY customer_state
ORDER BY customer_count DESC;


-- ============================================================
-- BUSINESS ANALYSIS: CUSTOMERS BY CITY
-- ============================================================

SELECT
    customer_city,
    customer_state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY customer_city, customer_state
ORDER BY customer_count DESC
LIMIT 20;


-- ============================================================
-- TABLE CREATION: SELLERS
-- ============================================================

CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);


-- ============================================================
-- DATA STRUCTURE CHECK: SELLERS
-- ============================================================

DESCRIBE sellers;


-- ============================================================
-- DATA CLEANUP: CLEAR SELLERS TABLE
-- ============================================================

TRUNCATE TABLE sellers;


-- ============================================================
-- DATA IMPORT: SELLERS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/sellers.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);


-- ============================================================
-- DATA VALIDATION: TOTAL SELLERS
-- ============================================================

SELECT COUNT(*) AS total_sellers
FROM sellers;


-- ============================================================
-- DATA VALIDATION: SAMPLE SELLER RECORDS
-- ============================================================

SELECT *
FROM sellers
LIMIT 10;


-- ============================================================
-- DATA QUALITY: MISSING SELLER VALUES
-- ============================================================

SELECT
    COUNT(*) AS total_sellers,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(seller_zip_code_prefix IS NULL) AS missing_zip_code,
    SUM(seller_city IS NULL) AS missing_city,
    SUM(seller_state IS NULL) AS missing_state
FROM sellers;


-- ============================================================
-- DATA QUALITY: DUPLICATE SELLER IDS
-- ============================================================

SELECT
    seller_id,
    COUNT(*) AS duplicate_count
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;


-- ============================================================
-- BUSINESS ANALYSIS: SELLERS BY STATE
-- ============================================================

SELECT
    seller_state,
    COUNT(*) AS seller_count
FROM sellers
GROUP BY seller_state
ORDER BY seller_count DESC;


-- ============================================================
-- BUSINESS ANALYSIS: SELLERS BY CITY
-- ============================================================

SELECT
    seller_city,
    seller_state,
    COUNT(*) AS seller_count
FROM sellers
GROUP BY seller_city, seller_state
ORDER BY seller_count DESC
LIMIT 20;

-- ============================================================
-- TABLE CREATION: PAYMENTS
-- ============================================================

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);


-- ============================================================
-- DATA STRUCTURE CHECK: PAYMENTS
-- ============================================================

DESCRIBE payments;


-- ============================================================
-- DATA CLEANUP: CLEAR PAYMENTS TABLE
-- ============================================================

TRUNCATE TABLE payments;


-- ============================================================
-- DATA IMPORT: PAYMENTS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);


-- ============================================================
-- DATA VALIDATION: TOTAL PAYMENT RECORDS
-- ============================================================

SELECT COUNT(*) AS total_payment_records
FROM payments;


-- ============================================================
-- DATA VALIDATION: SAMPLE PAYMENT RECORDS
-- ============================================================

SELECT *
FROM payments
LIMIT 10;


-- ============================================================
-- DATA QUALITY: MISSING PAYMENT VALUES
-- ============================================================

SELECT
    COUNT(*) AS total_payment_records,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(payment_type IS NULL) AS missing_payment_type,
    SUM(payment_value IS NULL) AS missing_payment_value
FROM payments;


-- ============================================================
-- BUSINESS ANALYSIS: PAYMENT METHOD DISTRIBUTION
-- ============================================================

SELECT
    payment_type,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- ============================================================
-- BUSINESS ANALYSIS: PAYMENT INSTALLMENT ANALYSIS
-- ============================================================

SELECT
    payment_installments,
    COUNT(*) AS payment_count,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payments
GROUP BY payment_installments
ORDER BY payment_installments;


-- ============================================================
-- BUSINESS ANALYSIS: OVERALL PAYMENT KPIs
-- ============================================================

SELECT
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value,
    MAX(payment_value) AS max_payment_value
FROM payments;

-- ============================================================
-- TABLE CREATION: REVIEWS
-- ============================================================

CREATE TABLE reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(255),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);


-- ============================================================
-- DATA STRUCTURE CHECK: REVIEWS
-- ============================================================

DESCRIBE reviews;


-- ============================================================
-- DATA CLEANUP: CLEAR REVIEWS TABLE
-- ============================================================

TRUNCATE TABLE reviews;


-- ============================================================
-- DATA IMPORT: REVIEWS
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/reviews.csv'
INTO TABLE reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    @review_creation_date,
    @review_answer_timestamp
)
SET
    review_creation_date =
        STR_TO_DATE(
            NULLIF(@review_creation_date, ''),
            '%Y-%m-%d %H:%i:%s'
        ),
    review_answer_timestamp =
        STR_TO_DATE(
            NULLIF(@review_answer_timestamp, ''),
            '%Y-%m-%d %H:%i:%s'
        );


-- ============================================================
-- DATA VALIDATION: TOTAL REVIEWS
-- ============================================================

SELECT COUNT(*) AS total_reviews
FROM reviews;


-- ============================================================
-- DATA VALIDATION: SAMPLE REVIEW RECORDS
-- ============================================================

SELECT *
FROM reviews
LIMIT 10;


-- ============================================================
-- DATA QUALITY: MISSING REVIEW VALUES
-- ============================================================

SELECT
    COUNT(*) AS total_reviews,
    SUM(review_id IS NULL) AS missing_review_id,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(review_score IS NULL) AS missing_review_score
FROM reviews;


-- ============================================================
-- BUSINESS ANALYSIS: REVIEW SCORE DISTRIBUTION
-- ============================================================

SELECT
    review_score,
    COUNT(*) AS review_count
FROM reviews
GROUP BY review_score
ORDER BY review_score;


-- ============================================================
-- BUSINESS ANALYSIS: AVERAGE REVIEW SCORE
-- ============================================================

SELECT
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM reviews;


-- ============================================================
-- BUSINESS ANALYSIS: POSITIVE VS NEGATIVE REVIEWS
-- ============================================================

SELECT
    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS review_category,
    COUNT(*) AS review_count
FROM reviews
GROUP BY
    CASE
        WHEN review_score >= 4 THEN 'Positive'
        WHEN review_score = 3 THEN 'Neutral'
        ELSE 'Negative'
    END
ORDER BY review_count DESC;

-- ============================================================
-- TABLE CREATION: GEOLOCATION
-- ============================================================

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat DECIMAL(10,6),
    geolocation_lng DECIMAL(10,6),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);


-- ============================================================
-- DATA STRUCTURE CHECK: GEOLOCATION
-- ============================================================

DESCRIBE geolocation;


-- ============================================================
-- DATA CLEANUP: CLEAR GEOLOCATION TABLE
-- ============================================================

TRUNCATE TABLE geolocation;


-- ============================================================
-- DATA IMPORT: GEOLOCATION
-- ============================================================

LOAD DATA LOCAL INFILE 'C:/Users/THIS-PC/Desktop/E-Commerce-Sales-Analytics/data/cleaned/geolocation.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
);


-- ============================================================
-- DATA VALIDATION: TOTAL GEOLOCATION RECORDS
-- ============================================================

SELECT COUNT(*) AS total_geolocation_records
FROM geolocation;


-- ============================================================
-- DATA VALIDATION: SAMPLE GEOLOCATION RECORDS
-- ============================================================

SELECT *
FROM geolocation
LIMIT 10;


-- ============================================================
-- DATA QUALITY: MISSING GEOLOCATION VALUES
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip_code,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    SUM(geolocation_city IS NULL) AS missing_city,
    SUM(geolocation_state IS NULL) AS missing_state
FROM geolocation;


-- ============================================================
-- BUSINESS ANALYSIS: GEOLOCATION RECORDS BY STATE
-- ============================================================

SELECT
    geolocation_state,
    COUNT(*) AS location_count
FROM geolocation
GROUP BY geolocation_state
ORDER BY location_count DESC;


-- ============================================================
-- BUSINESS ANALYSIS: GEOLOCATION RECORDS BY CITY
-- ============================================================

SELECT
    geolocation_city,
    geolocation_state,
    COUNT(*) AS location_count
FROM geolocation
GROUP BY geolocation_city, geolocation_state
ORDER BY location_count DESC
LIMIT 20;