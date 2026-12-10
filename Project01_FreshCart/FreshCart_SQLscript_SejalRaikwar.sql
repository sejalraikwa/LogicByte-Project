-- FreshCart (Project 1) tables. Works in MySQL 8 and SQLite.
-- 1) Run this file.  2) Import p1_products.csv into products.
-- 3) Import YOUR cleaned orders file (from Part B) into orders.
--    MySQL Workbench: right-click the table > Table Data Import Wizard.
--    DB Browser for SQLite: File > Import > Table from CSV file.

Use FreshCart;



CREATE TABLE products (
  product_id    VARCHAR(10)  PRIMARY KEY,
  product_name  VARCHAR(100) NOT NULL,
  category      VARCHAR(50)  NOT NULL,
  cost_price    DECIMAL(10,2) NOT NULL
);

CREATE TABLE orders (
  order_id        VARCHAR(12)  PRIMARY KEY,
  order_date      DATE         NOT NULL,   -- YYYY-MM-DD
  customer_id     VARCHAR(10)  NOT NULL,
  customer_name   VARCHAR(100) NOT NULL,
  city            VARCHAR(30)  NOT NULL,
  category        VARCHAR(50)  NOT NULL,
  product_name    VARCHAR(100) NOT NULL,
  quantity        INT          NOT NULL,
  unit_price      DECIMAL(10,2) NOT NULL,
  discount_pct    DECIMAL(5,2) NOT NULL DEFAULT 0,
  payment_mode    VARCHAR(10)  NOT NULL,   -- UPI, Card or COD
  delivery_status VARCHAR(12)  NOT NULL    -- Delivered, Cancelled or Returned
);


#Check the load
SELECT (SELECT COUNT(*) FROM orders)   AS orders_loaded,
       (SELECT COUNT(*) FROM products) AS products_loaded;


#KPI summary       
SELECT COUNT(*) AS total_orders,
       SUM(CASE WHEN o.delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered,
       SUM(CASE WHEN o.delivery_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       SUM(CASE WHEN o.delivery_status = 'Returned'  THEN 1 ELSE 0 END) AS returned,
       ROUND(100.0 * SUM(CASE WHEN o.delivery_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancellation_pct,
       ROUND(SUM(CASE WHEN o.delivery_status = 'Delivered'
                      THEN o.quantity * o.unit_price * (1 - o.discount_pct / 100.0) ELSE 0 END), 2) AS revenue,
       ROUND(SUM(CASE WHEN o.delivery_status = 'Delivered'
                      THEN o.quantity * o.unit_price * (1 - o.discount_pct / 100.0) - o.quantity * p.cost_price
                      ELSE 0 END), 2) AS profit,
       COUNT(DISTINCT o.customer_id) AS unique_customers
FROM orders o
JOIN products p ON p.product_name = o.product_name;

#Orders by status
SELECT delivery_status,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders
FROM orders
GROUP BY delivery_status
ORDER BY orders DESC;

#Monthly revenue and profit
SELECT SUBSTR(o.order_date, 1, 7) AS month,
       COUNT(*) AS delivered_orders,
       ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0)), 2) AS revenue,
       ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0)
                 - o.quantity * p.cost_price), 2) AS profit,
       ROUND(100.0 * SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0) - o.quantity * p.cost_price)
             / SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0)), 1) AS margin_pct
FROM orders o
JOIN products p ON p.product_name = o.product_name
WHERE o.delivery_status = 'Delivered'
GROUP BY SUBSTR(o.order_date, 1, 7)
ORDER BY month;

#Category summary
SELECT o.category,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN o.delivery_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       ROUND(100.0 * SUM(CASE WHEN o.delivery_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancellation_pct,
       ROUND(SUM(CASE WHEN o.delivery_status = 'Delivered'
                      THEN o.quantity * o.unit_price * (1 - o.discount_pct / 100.0) ELSE 0 END), 2) AS revenue,
       ROUND(SUM(CASE WHEN o.delivery_status = 'Delivered'
                      THEN o.quantity * o.unit_price * (1 - o.discount_pct / 100.0) - o.quantity * p.cost_price
                      ELSE 0 END), 2) AS profit
FROM orders o
JOIN products p ON p.product_name = o.product_name
GROUP BY o.category
ORDER BY revenue DESC;

#City cancellation rate
SELECT city,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN delivery_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancellation_pct
FROM orders
GROUP BY city
ORDER BY cancellation_pct DESC;

#Top 10 products by revenue
SELECT o.product_name,
       o.category,
       SUM(o.quantity) AS units_sold,
       ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0)), 2) AS revenue,
       ROUND(SUM(o.quantity * o.unit_price * (1 - o.discount_pct / 100.0)
                 - o.quantity * p.cost_price), 2) AS profit
FROM orders o
JOIN products p ON p.product_name = o.product_name
WHERE o.delivery_status = 'Delivered'
GROUP BY o.product_name, o.category
ORDER BY revenue DESC
LIMIT 10;

#Payment mix
SELECT payment_mode,
       COUNT(*) AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders,
       SUM(CASE WHEN delivery_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled,
       ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 1) AS cancellation_pct
FROM orders
GROUP BY payment_mode
ORDER BY orders DESC;