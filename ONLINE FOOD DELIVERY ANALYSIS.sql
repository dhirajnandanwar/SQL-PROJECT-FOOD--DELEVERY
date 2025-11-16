CREATE DATABASE SALES_DATA_ANALYSIS;
USE SALES_DATA_ANALYSIS;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE restaurants (
    restaurant_id INT PRIMARY KEY,
    name VARCHAR(100),
    city VARCHAR(50),
    cuisine_type VARCHAR(50),
    rating DECIMAL(2,1)
);

CREATE TABLE menu_items (
    item_id INT PRIMARY KEY,
    restaurant_id INT,
    item_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10,2),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id)
);

CREATE TABLE delivery_partners (
    partner_id INT PRIMARY KEY,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    vehicle_type VARCHAR(50),
    rating DECIMAL(2,1)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    restaurant_id INT,
    partner_id INT,
    order_time DATETIME,
    delivery_time DATETIME,
    status VARCHAR(20),
    payment_method VARCHAR(20),
    delivery_fee DECIMAL(10,2),
    discount_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id),
    FOREIGN KEY (partner_id) REFERENCES delivery_partners(partner_id)
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT,
    item_id INT,
    quantity INT,
    item_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (item_id) REFERENCES menu_items(item_id)
);

INSERT INTO customers VALUES
(1, 'Rahul Sharma', 'rahul@example.com', '9876543210', 'Mumbai', '2024-01-10'),
(2, 'Priya Singh', 'priya@example.com', '9876543211', 'Pune', '2024-02-05');

INSERT INTO restaurants VALUES
(1, 'Spice Hub', 'Mumbai', 'Indian', 4.3),
(2, 'Pizza World', 'Pune', 'Italian', 4.6);

INSERT INTO menu_items VALUES
(1, 1, 'Paneer Tikka', 'Starter', 250.00),
(2, 1, 'Butter Chicken', 'Main Course', 350.00),
(3, 2, 'Margherita Pizza', 'Pizza', 300.00),
(4, 2, 'Farmhouse Pizza', 'Pizza', 380.00);

INSERT INTO delivery_partners VALUES
(1, 'Amit Verma', '9998887771', 'Bike', 4.7),
(2, 'Kunal Mehta', '9998887772', 'Scooter', 4.5);

INSERT INTO orders VALUES
(101, 1, 1, 1, '2024-03-01 19:10:00', '2024-03-01 19:45:00', 'COMPLETED', 'UPI', 40.00, 50.00),
(102, 2, 2, 2, '2024-03-02 20:00:00', '2024-03-02 20:40:00', 'COMPLETED', 'CARD', 35.00, 0.00);

INSERT INTO order_items VALUES
(1, 101, 1, 2, 250.00),
(2, 101, 2, 1, 350.00),
(3, 102, 3, 1, 300.00),
(4, 102, 4, 1, 380.00);

SELECT * FROM customers;
SELECT * FROM restaurants;
SELECT * FROM menu_items;
SELECT * FROM delivery_partners;
SELECT * FROM orders;
SELECT * FROM order_items;

-- TOTAL REVENUE PER ORDER
-- (ITEM + DELIVERY - DISCOUNT)

SELECT 
    o.order_id,
    SUM(oi.quantity * oi.item_price) 
        + o.delivery_fee 
        - o.discount_amount AS order_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'COMPLETED'
GROUP BY o.order_id;

-- 2) TOP 5 CUSTOMER BY TOTAL SPENDING

SELECT 
    c.customer_id,
    c.full_name,
    SUM(oi.quantity * oi.item_price + o.delivery_fee - o.discount_amount) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'COMPLETED'
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC
LIMIT 5;

-- 3) REVENUE BY CITY

SELECT 
    r.city,
    SUM(oi.quantity * oi.item_price + o.delivery_fee - o.discount_amount) AS city_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'COMPLETED'
GROUP BY r.city
ORDER BY city_revenue DESC;

-- 4) BEST PERFORMANCE RESTOURANT BY REVENUE

SELECT 
    r.restaurant_id,
    r.name,
    SUM(oi.quantity * oi.item_price + o.delivery_fee - o.discount_amount) AS restaurant_revenue
FROM restaurants r
JOIN orders o ON r.restaurant_id = o.restaurant_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'COMPLETED'
GROUP BY r.restaurant_id, r.name
ORDER BY restaurant_revenue DESC;

-- 5 ) AVERAGE DLEVERY TIME PER CITY

SELECT 
    r.city,
    AVG(TIMESTAMPDIFF(MINUTE, o.order_time, o.delivery_time)) AS avg_delivery_minutes
FROM orders o
JOIN restaurants r ON o.restaurant_id = r.restaurant_id
WHERE o.status = 'COMPLETED'
GROUP BY r.city;

-- 6) MOST POPULER MENUE ITEM 

SELECT 
    mi.item_id,
    mi.item_name,
    mi.category,
    SUM(oi.quantity) AS total_quantity_sold
FROM menu_items mi
JOIN order_items oi ON mi.item_id = oi.item_id
GROUP BY mi.item_id, mi.item_name, mi.category
ORDER BY total_quantity_sold DESC;

-- 7 ) REPEAT VS NEW CUSTOMERS

WITH order_counts AS (
    SELECT 
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN total_orders = 1 THEN 'New'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS customer_count
FROM order_counts
GROUP BY customer_type;



