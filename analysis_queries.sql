USE online_shopping;

-- 1. Quick table counts
SELECT 'Customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'Categories', COUNT(*) FROM categories
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Orders', COUNT(*) FROM orders
UNION ALL
SELECT 'Order Details', COUNT(*) FROM orderdetails
UNION ALL
SELECT 'Payments', COUNT(*) FROM payments;

-- 2. Orders placed by each customer, including customers with no orders
SELECT
    c.customer_id,
    c.name AS customer_name,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.total_amount), 0) AS total_order_value
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_order_value DESC;

-- 3. Rank customers by purchase value (cancelled orders excluded)
SELECT
    c.customer_id,
    c.name AS customer_name,
    SUM(o.total_amount) AS purchase_value,
    RANK() OVER (ORDER BY SUM(o.total_amount) DESC) AS customer_rank
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.name;

-- 4. Product-wise quantity sold and sales value
SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS units_sold,
    SUM(od.quantity * od.unit_price) AS sales_value
FROM products AS p
JOIN orderdetails AS od
    ON od.product_id = p.product_id
JOIN orders AS o
    ON o.order_id = od.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY p.product_id, p.product_name
ORDER BY sales_value DESC;

-- 5. Top five products by sales value
SELECT
    p.product_id,
    p.product_name,
    SUM(od.quantity) AS units_sold,
    SUM(od.quantity * od.unit_price) AS sales_value
FROM products AS p
JOIN orderdetails AS od
    ON od.product_id = p.product_id
JOIN orders AS o
    ON o.order_id = od.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY p.product_id, p.product_name
ORDER BY sales_value DESC
LIMIT 5;

-- 6. Category-wise sales report
SELECT
    c.category_id,
    c.category_name,
    SUM(od.quantity * od.unit_price) AS sales_value
FROM categories AS c
JOIN products AS p
    ON p.category_id = c.category_id
JOIN orderdetails AS od
    ON od.product_id = p.product_id
JOIN orders AS o
    ON o.order_id = od.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.category_id, c.category_name
ORDER BY sales_value DESC;

-- 7. Monthly sales report
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(od.quantity * od.unit_price) AS sales_value
FROM orders AS o
JOIN orderdetails AS od
    ON od.order_id = o.order_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- 8. Daily order and sales summary
SELECT
    DATE(order_date) AS order_day,
    COUNT(*) AS total_orders,
    SUM(total_amount) AS order_value
FROM orders
WHERE status NOT IN ('Cancelled', 'Returned')
GROUP BY DATE(order_date)
ORDER BY order_day;

-- 9. Payment status summary
SELECT
    payment_status,
    COUNT(*) AS payment_count,
    SUM(amount) AS payment_value
FROM payments
GROUP BY payment_status
ORDER BY payment_count DESC;

-- 10. Order status summary
SELECT
    status,
    COUNT(*) AS order_count,
    SUM(total_amount) AS order_value
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- 11. Customers who have never placed an order
SELECT c.customer_id, c.name
FROM customers AS c
LEFT JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- 12. Products that have never appeared in an order
SELECT p.product_id, p.product_name, p.price, p.stock
FROM products AS p
LEFT JOIN orderdetails AS od
    ON od.product_id = p.product_id
WHERE od.product_id IS NULL;

-- 13. Low-stock and out-of-stock products
SELECT product_id, product_name, stock
FROM products
WHERE stock <= 3
ORDER BY stock, product_name;

-- 14. Customers with at least Rs. 5,000 in non-cancelled orders
SELECT
    c.customer_id,
    c.name,
    SUM(o.total_amount) AS purchase_value
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id, c.name
HAVING SUM(o.total_amount) >= 5000
ORDER BY purchase_value DESC;

-- 15. Average order value (one row for the full report)
SELECT
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
WHERE status NOT IN ('Cancelled', 'Returned');

-- 16. Best-selling product in each category (CTE + RANK)
WITH product_sales AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(od.quantity * od.unit_price) AS sales_value
    FROM categories AS c
    JOIN products AS p
        ON p.category_id = c.category_id
    JOIN orderdetails AS od
        ON od.product_id = p.product_id
    JOIN orders AS o
        ON o.order_id = od.order_id
    WHERE o.status NOT IN ('Cancelled', 'Returned')
    GROUP BY c.category_name, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        product_sales.*,
        RANK() OVER (
            PARTITION BY category_name
            ORDER BY sales_value DESC
        ) AS product_rank
    FROM product_sales
)
SELECT category_name, product_id, product_name, sales_value
FROM ranked_products
WHERE product_rank = 1
ORDER BY category_name;

-- 17. Most recent order for each customer (CTE + ROW_NUMBER)
WITH ranked_orders AS (
    SELECT
        o.*,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY order_date DESC, order_id DESC
        ) AS row_num
    FROM orders AS o
)
SELECT
    c.customer_id,
    c.name,
    ro.order_id,
    ro.order_date,
    ro.status
FROM ranked_orders AS ro
JOIN customers AS c
    ON c.customer_id = ro.customer_id
WHERE ro.row_num = 1
ORDER BY c.customer_id;

-- 18. Repeat customers (two or more non-cancelled orders)
SELECT
    c.customer_id,
    c.name,
    COUNT(*) AS order_count
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.customer_id
WHERE o.status NOT IN ('Cancelled', 'Returned')
GROUP BY c.customer_id, c.name
HAVING COUNT(*) >= 2
ORDER BY order_count DESC;

-- 19. Monthly running sales total (CTE + window function)
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(total_amount) AS monthly_sales
    FROM orders
    WHERE status NOT IN ('Cancelled', 'Returned')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    sales_month,
    monthly_sales,
    SUM(monthly_sales) OVER (ORDER BY sales_month) AS running_total
FROM monthly_sales
ORDER BY sales_month;

-- 20. Dashboard KPI values
SELECT
    (SELECT COUNT(*) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM products) AS total_products,
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COALESCE(SUM(total_amount), 0)
     FROM orders
     WHERE status NOT IN ('Cancelled', 'Returned')) AS net_order_value,
    (SELECT ROUND(AVG(total_amount), 2)
     FROM orders
     WHERE status NOT IN ('Cancelled', 'Returned')) AS average_order_value,
    (SELECT COUNT(*) FROM payments
     WHERE payment_status = 'Success') AS successful_payments,
    (SELECT COALESCE(SUM(stock), 0) FROM products) AS units_in_stock;
