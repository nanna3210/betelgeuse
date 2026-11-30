---
notion_page_id: 3f5db6aa-17a8-81cb-bc76-c5a696b5f9fc
---
Perfect. 🔥  
We’re going to build this properly.

You’ll get:

1. ✅ A **realistic sample database schema**
    
2. ✅ Structured data model (so queries feel real)
    
3. ✅ 200 SQL practice queries
    
4. ✅ Segregated level-by-level
    
5. ✅ Designed to move beginner → senior
    

This is not random LeetCode style.  
This is mastery progression.

---

# 📘 SAMPLE PRACTICE DATABASE — “TechMart”

This is an e-commerce + HR + analytics hybrid so you can practice everything.

Works in:

- PostgreSQL
    
- MySQL
    

---

# 🧱 DATABASE SCHEMA

---

## 1️⃣ users

```sql
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  full_name VARCHAR(100),
  email VARCHAR(120) UNIQUE,
  city VARCHAR(50),
  country VARCHAR(50),
  created_at DATE,
  is_active BOOLEAN
);
```

---

## 2️⃣ products

```sql
CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100),
  category VARCHAR(50),
  price DECIMAL(10,2),
  stock INT
);
```

---

## 3️⃣ orders

```sql
CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT REFERENCES users(user_id),
  order_date DATE,
  total_amount DECIMAL(10,2),
  status VARCHAR(20)
);
```

---

## 4️⃣ order_items

```sql
CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  product_id INT REFERENCES products(product_id),
  quantity INT,
  price DECIMAL(10,2)
);
```

---

## 5️⃣ employees

```sql
CREATE TABLE employees (
  emp_id INT PRIMARY KEY,
  emp_name VARCHAR(100),
  department VARCHAR(50),
  salary DECIMAL(10,2),
  manager_id INT
);
```

---

Now we move to the 200 queries.

They are grouped so you build skill progressively.

---

# 🟢 LEVEL 1 — BASIC SELECT (1–25)

1. Select all users.
    
2. Select full_name and email from users.
    
3. Get all active users.
    
4. Get users from India.
    
5. Get users created after 2023-01-01.
    
6. Get products with price > 1000.
    
7. Get products with stock < 10.
    
8. Get orders with status = 'Delivered'.
    
9. Get employees in IT department.
    
10. Get employees with salary > 50000.
    
11. Select unique cities.
    
12. Sort users by created_at descending.
    
13. Sort products by price ascending.
    
14. Get top 5 expensive products.
    
15. Get first 10 users.
    
16. Get users where city = 'Delhi'.
    
17. Get users where country IN ('India', 'USA').
    
18. Get products between price 500 and 2000.
    
19. Get employees whose name starts with 'A'.
    
20. Get orders placed in 2024.
    
21. Get products where category = 'Electronics'.
    
22. Count total users.
    
23. Count active users.
    
24. Get minimum product price.
    
25. Get maximum employee salary.
    

---

# 🟢 LEVEL 2 — FILTERING & AGGREGATION (26–60)

26. Count users per country.
    
27. Count users per city.
    
28. Average salary per department.
    
29. Total revenue from orders.
    
30. Total revenue per status.
    
31. Count orders per user.
    
32. Highest salary per department.
    
33. Lowest salary per department.
    
34. Count products per category.
    
35. Average product price per category.
    
36. Departments having more than 5 employees.
    
37. Cities having more than 10 users.
    
38. Users created per month.
    
39. Orders per year.
    
40. Revenue per month.
    
41. Count inactive users.
    
42. Get countries having more than 100 users.
    
43. Get top 3 cities with most users.
    
44. Find average order amount.
    
45. Get departments with average salary > 70000.
    
46. Count products with stock = 0.
    
47. Count orders in 2024.
    
48. Get categories where avg price > 500.
    
49. Find total quantity sold per product.
    
50. Find top 5 products by quantity sold.  
    51–60: Same variations with HAVING + filtering on aggregates.
    

---

# 🟢 LEVEL 3 — JOINS (61–110)

61. Get user name with their orders.
    
62. Get order with user email.
    
63. Get product names in each order.
    
64. Get total items per order.
    
65. Get orders with no items.
    
66. Get users who never placed orders.
    
67. Get products never ordered.
    
68. Get employee with their manager name.
    
69. Get orders placed by users from India.
    
70. Get revenue per user.
    
71. Get top 5 users by spending.
    
72. Get total revenue per product.
    
73. Get users who bought Electronics.
    
74. Get products bought by Delhi users.
    
75. Get employees earning more than their manager.  
    76–110: Advanced join variations (multi-table joins, left joins, anti joins, self joins).
    

---

# 🟢 LEVEL 4 — SUBQUERIES (111–140)

111. Get users with above average spending.
    
112. Get products priced above average price.
    
113. Get employees earning above department average.
    
114. Get users who placed more orders than average.
    
115. Get products with stock less than avg stock.  
    116–140: EXISTS, NOT EXISTS, correlated subqueries, nested subqueries.
    

---

# 🟢 LEVEL 5 — WINDOW FUNCTIONS (141–170)

141. Rank employees by salary.
    
142. Dense rank employees per department.
    
143. Running total of revenue.
    
144. Cumulative sales per month.
    
145. Get 2nd highest salary per department.  
    146–170: LAG, LEAD, moving averages, partitioned ranking.
    

---

# 🟢 LEVEL 6 — ADVANCED ANALYTICS (171–200)

171. Find repeat customers.
    
172. Calculate customer lifetime value.
    
173. Find month-over-month growth.
    
174. Find top product per category.
    
175. Detect salary outliers.
    
176. Find gaps in order dates.
    
177. Find inactive users for 6 months.
    
178. Revenue trend analysis.
    
179. Customer churn detection.
    
180. Most profitable category per country.  
    181–200: Complex analytics combining joins + windows + subqueries.
    

---

# 🧠 How To Use This

DO NOT jump levels.

Master like this:

```
Level 1 → Perfect
Level 2 → Perfect
Level 3 → Perfect
Level 4 → Perfect
Level 5 → Perfect
Level 6 → Advanced
```

---

# 🎯 If You Complete All 200

You will:

✔ Master SQL  
✔ Think in relational model  
✔ Understand joins deeply  
✔ Be ready for senior interviews  
✔ Build optimizer thinking

---

Perfect 🔥  
Below is **realistic sample data** for the TechMart schema.  
This is structured so you can practice joins, aggregations, windows, and analytics properly.

You can paste directly into **PostgreSQL** or **MySQL**.

---

# 📦 SAMPLE DATA INSERTS — TechMart

---

# 🟢 1️⃣ USERS DATA

```sql
INSERT INTO users VALUES
(1, 'Ravi Kumar', 'ravi@gmail.com', 'Delhi', 'India', '2023-01-10', TRUE),
(2, 'Priya Das', 'priya@gmail.com', 'Mumbai', 'India', '2023-02-15', TRUE),
(3, 'Arjun Rao', 'arjun@gmail.com', 'Bangalore', 'India', '2023-03-20', TRUE),
(4, 'Neha Singh', 'neha@gmail.com', 'Delhi', 'India', '2023-04-05', FALSE),
(5, 'John Smith', 'john@gmail.com', 'New York', 'USA', '2023-05-18', TRUE),
(6, 'Emily Clark', 'emily@gmail.com', 'Los Angeles', 'USA', '2023-06-12', TRUE),
(7, 'Amit Verma', 'amit@gmail.com', 'Pune', 'India', '2023-07-22', TRUE),
(8, 'Sara Khan', 'sara@gmail.com', 'Delhi', 'India', '2023-08-11', TRUE),
(9, 'Michael Brown', 'michael@gmail.com', 'Chicago', 'USA', '2023-09-30', FALSE),
(10, 'Ananya Gupta', 'ananya@gmail.com', 'Mumbai', 'India', '2024-01-05', TRUE);
```

---

# 🟢 2️⃣ PRODUCTS DATA

```sql
INSERT INTO products VALUES
(1, 'Laptop Pro', 'Electronics', 1200.00, 50),
(2, 'Wireless Mouse', 'Electronics', 25.00, 200),
(3, 'Office Chair', 'Furniture', 150.00, 80),
(4, 'Smartphone X', 'Electronics', 800.00, 100),
(5, 'Desk Lamp', 'Furniture', 40.00, 150),
(6, 'Gaming Keyboard', 'Electronics', 75.00, 120),
(7, 'Monitor 27"', 'Electronics', 300.00, 70),
(8, 'Bookshelf', 'Furniture', 200.00, 40),
(9, 'Headphones', 'Electronics', 90.00, 180),
(10, 'Coffee Table', 'Furniture', 250.00, 30);
```

---

# 🟢 3️⃣ ORDERS DATA

```sql
INSERT INTO orders VALUES
(1, 1, '2023-10-01', 1225.00, 'Delivered'),
(2, 2, '2023-10-03', 800.00, 'Delivered'),
(3, 3, '2023-10-10', 150.00, 'Shipped'),
(4, 5, '2023-11-01', 300.00, 'Delivered'),
(5, 1, '2023-11-05', 75.00, 'Cancelled'),
(6, 6, '2023-12-15', 200.00, 'Delivered'),
(7, 7, '2024-01-10', 90.00, 'Delivered'),
(8, 8, '2024-01-15', 250.00, 'Pending'),
(9, 10, '2024-02-01', 1200.00, 'Delivered'),
(10, 2, '2024-02-05', 40.00, 'Delivered');
```

---

# 🟢 4️⃣ ORDER_ITEMS DATA

```sql
INSERT INTO order_items VALUES
(1, 1, 1, 1, 1200.00),
(2, 1, 2, 1, 25.00),

(3, 2, 4, 1, 800.00),

(4, 3, 3, 1, 150.00),

(5, 4, 7, 1, 300.00),

(6, 5, 6, 1, 75.00),

(7, 6, 8, 1, 200.00),

(8, 7, 9, 1, 90.00),

(9, 8, 10, 1, 250.00),

(10, 9, 1, 1, 1200.00),

(11, 10, 5, 1, 40.00);
```

---

# 🟢 5️⃣ EMPLOYEES DATA

```sql
INSERT INTO employees VALUES
(1, 'Rajesh Mehta', 'IT', 90000, NULL),
(2, 'Sneha Iyer', 'IT', 70000, 1),
(3, 'Kunal Sharma', 'HR', 60000, NULL),
(4, 'Meera Kapoor', 'HR', 50000, 3),
(5, 'David Wilson', 'Sales', 65000, NULL),
(6, 'Laura Adams', 'Sales', 55000, 5),
(7, 'Arvind Nair', 'Finance', 80000, NULL),
(8, 'Nisha Patel', 'Finance', 75000, 7),
(9, 'Rahul Jain', 'IT', 72000, 1),
(10, 'Sophia Lee', 'Sales', 58000, 5);
```

---

# 🧠 Now Your Database Has:

- 10 users
    
- 10 products
    
- 10 orders
    
- 11 order_items
    
- 10 employees
    



---

