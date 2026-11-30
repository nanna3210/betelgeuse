---
notion_page_id: 3f5db6aa-17a8-81a6-bdcd-d451139a7c02
---
# Data (MySQL)

This document explains the sample data inserted in `data.sql`.

## Data Overview
- 10 users across multiple cities
- 3 suppliers and 10 products
- 3 warehouses with inventory
- Orders across different statuses
- Payments, shipments, reviews, and coupons

## Data SQL
```sql
USE interview_prep;

INSERT INTO roles (role_name) VALUES
('ADMIN'),('CUSTOMER'),('SUPPORT');

INSERT INTO users (full_name, email, city) VALUES
('Asha Nair','asha@example.com','Chennai'),
('Rohan Iyer','rohan@example.com','Bengaluru'),
('Priya Sen','priya@example.com','Pune'),
('Vikram Rao','vikram@example.com','Hyderabad'),
('Neha Gupta','neha@example.com','Delhi'),
('Kiran Das','kiran@example.com','Mumbai'),
('Arun Malik','arun@example.com','Jaipur'),
('Zara Khan','zara@example.com','Kolkata'),
('Imran Ali','imran@example.com','Lucknow'),
('Meera Joshi','meera@example.com','Ahmedabad');

INSERT INTO user_roles (user_id, role_id) VALUES
(1,1),(1,2),(2,2),(3,2),(4,2),(5,2),(6,2),(7,2),(8,2),(9,2),(10,2),(2,3);

INSERT INTO categories (category_name) VALUES
('Electronics'),('Books'),('Home'),('Sports'),('Fashion');

INSERT INTO suppliers (supplier_name, country) VALUES
('Orion Traders','India'),
('Northwind Supplies','USA'),
('Zenith Imports','Germany');

INSERT INTO products (product_name, supplier_id, price, active) VALUES
('Noise Cancelling Headphones',1,199.99,1),
('Mechanical Keyboard',1,89.50,1),
('Coffee Grinder',2,49.00,1),
('Yoga Mat',2,25.00,1),
('Running Shoes',3,120.00,1),
('Spring Boot in Action',2,35.00,1),
('Angular Deep Dive',2,42.00,1),
('Stainless Steel Pan',1,55.00,1),
('Smart LED Bulb',3,15.00,1),
('Travel Backpack',3,65.00,1);

INSERT INTO product_categories (product_id, category_id) VALUES
(1,1),(2,1),(3,3),(4,4),(5,4),(6,2),(7,2),(8,3),(9,1),(10,5);

INSERT INTO warehouses (warehouse_name, city) VALUES
('Central WH','Bengaluru'),
('North WH','Delhi'),
('West WH','Mumbai');

INSERT INTO inventory (product_id, warehouse_id, quantity) VALUES
(1,1,40),(2,1,60),(3,1,30),(4,1,80),(5,2,50),
(6,2,70),(7,2,45),(8,3,35),(9,3,100),(10,3,55);

INSERT INTO inventory_movements (product_id, warehouse_id, movement_type, quantity) VALUES
(1,1,'IN',40),(2,1,'IN',60),(3,1,'IN',30),(4,1,'IN',80),
(5,2,'IN',50),(6,2,'IN',70),(7,2,'IN',45),(8,3,'IN',35),
(9,3,'IN',100),(10,3,'IN',55),
(1,1,'OUT',3),(2,1,'OUT',2),(6,2,'OUT',1),(9,3,'OUT',5);

INSERT INTO orders (user_id, order_status, order_total, placed_at) VALUES
(2,'PAID',289.49,'2025-12-01 10:30:00'),
(3,'SHIPPED',49.00,'2025-12-05 12:15:00'),
(4,'DELIVERED',120.00,'2025-12-07 15:20:00'),
(5,'CANCELLED',35.00,'2025-12-10 09:00:00'),
(6,'PAID',90.00,'2025-12-12 18:45:00'),
(2,'DELIVERED',55.00,'2025-12-20 11:05:00');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1,1,1,199.99),(1,2,1,89.50),
(2,3,1,49.00),
(3,5,1,120.00),
(4,6,1,35.00),
(5,2,1,89.50),
(5,9,1,15.00),
(6,8,1,55.00);

INSERT INTO payments (order_id, payment_method, amount, paid_at) VALUES
(1,'CARD',289.49,'2025-12-01 10:31:00'),
(2,'UPI',49.00,'2025-12-05 12:16:00'),
(3,'CARD',120.00,'2025-12-07 15:22:00'),
(5,'NETBANKING',90.00,'2025-12-12 18:46:00'),
(6,'CARD',55.00,'2025-12-20 11:06:00');

INSERT INTO shipments (order_id, courier, tracking_number, shipped_at, delivered_at) VALUES
(2,'DHL','DHL123','2025-12-06 09:00:00','2025-12-08 14:00:00'),
(3,'BlueDart','BD456','2025-12-08 10:00:00','2025-12-10 16:30:00'),
(6,'FedEx','FX999','2025-12-21 09:30:00','2025-12-23 13:10:00');

INSERT INTO reviews (product_id, user_id, rating, comment, created_at) VALUES
(1,2,5,'Excellent sound','2025-12-02 11:00:00'),
(2,6,4,'Solid build','2025-12-13 09:30:00'),
(6,5,3,'Good content','2025-12-11 10:00:00');

INSERT INTO coupons (code, discount_percent, active) VALUES
('SAVE10',10,1),('NEWUSER',15,1),('EXPIRED5',5,0);

INSERT INTO order_coupons (order_id, coupon_id) VALUES
(1,1),(2,2);
```
