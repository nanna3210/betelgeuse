---
notion_page_id: 3f5db6aa-17a8-81f3-8abc-edd9d817a481
---
I'll enhance your eCommerce database by adding more tables to support additional functionality and provide sample data for practice with various MySQL queries (e.g., joins, aggregations, subqueries, etc.). I'll add tables for suppliers, product reviews, shipping details, and discounts, and include sample data for all tables.

```sql
-- Create database and use it
CREATE DATABASE ecommerce_db;
USE ecommerce_db;

-- Create customers table
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    city VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Create categories table
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

-- Create products table
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Create orders table
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('PENDING','SHIPPED','DELIVERED','CANCELLED') DEFAULT 'PENDING',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Create order_items table
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Create payments table
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    amount DECIMAL(10,2),
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    method ENUM('CREDIT_CARD','DEBIT_CARD','PAYPAL','CASH'),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Create suppliers table
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100),
    contact_phone VARCHAR(20),
    address VARCHAR(200)
);

-- Create product_suppliers table (to link products with suppliers)
CREATE TABLE product_suppliers (
    product_id INT,
    supplier_id INT,
    supply_price DECIMAL(10,2),
    PRIMARY KEY (product_id, supplier_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

-- Create product_reviews table
CREATE TABLE product_reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT,
    customer_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    review_text TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- Create shipping_details table
CREATE TABLE shipping_details (
    shipping_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    shipping_address VARCHAR(200),
    shipping_method ENUM('STANDARD','EXPRESS','OVERNIGHT') DEFAULT 'STANDARD',
    shipping_cost DECIMAL(10,2),
    tracking_number VARCHAR(50),
    shipped_date DATETIME,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Create discounts table
CREATE TABLE discounts (
    discount_id INT AUTO_INCREMENT PRIMARY KEY,
    discount_code VARCHAR(50) UNIQUE,
    discount_percentage DECIMAL(5,2),
    start_date DATETIME,
    end_date DATETIME,
    min_order_amount DECIMAL(10,2)
);

-- Insert sample data into customers
INSERT INTO customers (name, email, phone, city) VALUES
('John Doe', 'john.doe@email.com', '555-0101', 'New York'),
('Jane Smith', 'jane.smith@email.com', '555-0102', 'Los Angeles'),
('Alice Johnson', 'alice.j@email.com', '555-0103', 'Chicago'),
('Bob Brown', 'bob.brown@email.com', '555-0104', 'Houston'),
('Emma Wilson', 'emma.w@email.com', '555-0105', 'Miami');

-- Insert sample data into categories
INSERT INTO categories (category_name) VALUES
('Electronics'),
('Clothing'),
('Books'),
('Home & Kitchen'),
('Sports');

-- Insert sample data into products
INSERT INTO products (product_name, price, stock, category_id) VALUES
('Smartphone', 699.99, 50, 1),
('Laptop', 1299.99, 30, 1),
('T-Shirt', 19.99, 100, 2),
('Novel', 14.99, 200, 3),
('Coffee Maker', 49.99, 40, 4),
('Soccer Ball', 29.99, 60, 5);

-- Insert sample data into suppliers
INSERT INTO suppliers (supplier_name, contact_email, contact_phone, address) VALUES
('TechTrend', 'contact@techtrend.com', '555-0201', '123 Tech St, Silicon Valley'),
('FashionHub', 'info@fashionhub.com', '555-0202', '456 Style Ave, New York'),
('BookWorld', 'support@bookworld.com', '555-0203', '789 Read Rd, Chicago');

-- Insert sample data into product_suppliers
INSERT INTO product_suppliers (product_id, supplier_id, supply_price) VALUES
(1, 1, 600.00),
(2, 1, 1100.00),
(3, 2, 10.00),
(4, 3, 8.00),
(5, 1, 40.00),
(6, 2, 20.00);

-- Insert sample data into orders
INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2025-09-01 10:00:00', 'DELIVERED'),
(2, '2025-09-02 12:00:00', 'SHIPPED'),
(3, '2025-09-03 15:00:00', 'PENDING'),
(4, '2025-09-04 09:00:00', 'CANCELLED'),
(5, '2025-09-05 11:00:00', 'DELIVERED');

-- Insert sample data into order_items
INSERT INTO order_items (order_id, product_id, quantity) VALUES
(1, 1, 2),
(1, 3, 1),
(2, 2, 1),
(3, 4, 3),
(4, 5, 1),
(5, 6, 2);

-- Insert sample data into payments
INSERT INTO payments (order_id, amount, payment_date, method) VALUES
(1, 719.97, '2025-09-01 10:05:00', 'CREDIT_CARD'),
(2, 1299.99, '2025-09-02 12:05:00', 'PAYPAL'),
(3, 44.97, '2025-09-03 15:05:00', 'DEBIT_CARD'),
(4, 49.99, '2025-09-04 09:05:00', 'CASH'),
(5, 59.98, '2025-09-05 11:05:00', 'CREDIT_CARD');

-- Insert sample data into product_reviews
INSERT INTO product_reviews (product_id, customer_id, rating, review_text, review_date) VALUES
(1, 1, 5, 'Great smartphone, very fast!', '2025-09-02 08:00:00'),
(2, 2, 4, 'Good laptop but battery life could be better.', '2025-09-03 09:00:00'),
(3, 3, 3, 'Decent t-shirt, but color faded quickly.', '2025-09-04 10:00:00'),
(4, 4, 5, 'Amazing book, couldn’t put it down!', '2025-09-05 11:00:00'),
(5, 5, 4, 'Good coffee maker for the price.', '2025-09-06 12:00:00');

-- Insert sample data into shipping_details
INSERT INTO shipping_details (order_id, shipping_address, shipping_method, shipping_cost, tracking_number, shipped_date) VALUES
(1, '123 Main St, New York', 'STANDARD', 5.99, 'TRK123456', '2025-09-01 12:00:00'),
(2, '456 Oak Ave, Los Angeles', 'EXPRESS', 15.99, 'TRK789012', '2025-09-02 14:00:00'),
(3, '789 Pine Rd, Chicago', 'STANDARD', 5.99, NULL, NULL),
(4, '321 Elm St, Houston', 'STANDARD', 5.99, NULL, NULL),
(5, '654 Cedar Ln, Miami', 'OVERNIGHT', 25.99, 'TRK345678', '2025-09-05 13:00:00');

-- Insert sample data into discounts
INSERT INTO discounts (discount_code, discount_percentage, start_date, end_date, min_order_amount) VALUES
('SAVE10', 10.00, '2025-09-01 00:00:00', '2025-09-30 23:59:59', 50.00),
('BIGSALE20', 20.00, '2025-10-01 00:00:00', '2025-10-15 23:59:59', 100.00),
('FIRSTORDER', 15.00, '2025-09-01 00:00:00', '2025-12-31 23:59:59', 25.00);
```