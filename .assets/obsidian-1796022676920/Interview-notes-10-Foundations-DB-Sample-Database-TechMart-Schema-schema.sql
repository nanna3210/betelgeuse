CREATE TABLE users (
  user_id INT PRIMARY KEY,
  full_name VARCHAR(100),
  email VARCHAR(120) UNIQUE,
  city VARCHAR(50),
  country VARCHAR(50),
  created_at DATE,
  is_active BOOLEAN
);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100),
  category VARCHAR(50),
  price DECIMAL(10,2),
  stock INT
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT REFERENCES users(user_id),
  order_date DATE,
  total_amount DECIMAL(10,2),
  status VARCHAR(20)
);

CREATE TABLE order_items (
  order_item_id INT PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  product_id INT REFERENCES products(product_id),
  quantity INT,
  price DECIMAL(10,2)
);

CREATE TABLE employees (
  emp_id INT PRIMARY KEY,
  emp_name VARCHAR(100),
  department VARCHAR(50),
  salary DECIMAL(10,2),
  manager_id INT
);
