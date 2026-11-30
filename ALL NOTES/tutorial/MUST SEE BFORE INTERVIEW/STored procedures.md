---
notion_page_id: 3f5db6aa-17a8-81b9-b46b-fe97b4aabc2d
---
A **Stored Procedure** is a precompiled set of SQL statements stored inside the database that you can execute whenever needed.

Think of it like a **function/method inside the database**.

Instead of sending many SQL queries from your application repeatedly, you store the logic once in the DB and call it.

---

# Why Stored Procedures Exist

Without stored procedures:

```java
// App sends multiple SQL queries
INSERT INTO orders ...
UPDATE inventory ...
INSERT INTO payments ...
```

Every request:

- travels over network
    
- gets parsed again
    
- optimized again
    
- executed again
    

With stored procedure:

```sql
CALL place_order(...);
```

Database already knows the logic.

---

# Real Production Example

Suppose you are building:

- Banking system
    
- E-commerce app
    
- Payroll system
    
- Inventory management
    

When placing an order you may need:

1. Insert order
    
2. Reduce stock
    
3. Create payment entry
    
4. Update shipment table
    
5. Commit transaction
    

All must happen together.

Instead of handling this in application code:

```java
orderRepository.save(...)
inventoryRepository.update(...)
paymentRepository.save(...)
```

You can move all logic into DB.

---

# Basic Stored Procedure Syntax

Example in MySQL:

```sql
DELIMITER //

CREATE PROCEDURE get_all_users()
BEGIN
    SELECT * FROM users;
END //

DELIMITER ;
```

Execute:

```sql
CALL get_all_users();
```

---

# What Happened Here

```sql
CREATE PROCEDURE get_all_users()
```

Creates a procedure named:

```text
get_all_users
```

---

```sql
BEGIN
    SELECT * FROM users;
END
```

Procedure body.

---

# Procedure With Parameters

```sql
DELIMITER //

CREATE PROCEDURE get_user_by_id(IN user_id INT)
BEGIN
    SELECT * 
    FROM users
    WHERE id = user_id;
END //

DELIMITER ;
```

Execute:

```sql
CALL get_user_by_id(5);
```

---

# IN, OUT, INOUT Parameters

## IN

Input only.

```sql
(IN id INT)
```

---

## OUT

Returns value.

```sql
DELIMITER //

CREATE PROCEDURE total_users(OUT total INT)
BEGIN
    SELECT COUNT(*) INTO total FROM users;
END //

DELIMITER ;
```

Usage:

```sql
CALL total_users(@count);

SELECT @count;
```

---

## INOUT

Both input and output.

---

# Procedure With Business Logic

Example:

```sql
DELIMITER //

CREATE PROCEDURE transfer_money(
    IN sender INT,
    IN receiver INT,
    IN amount DECIMAL(10,2)
)
BEGIN

    UPDATE accounts
    SET balance = balance - amount
    WHERE id = sender;

    UPDATE accounts
    SET balance = balance + amount
    WHERE id = receiver;

END //

DELIMITER ;
```

---

# Why Companies Use Stored Procedures

## 1. Performance

Database parses & optimizes once.

Less network round trips.

Instead of:

```text
App -> DB -> App -> DB -> App
```

Only:

```text
App -> DB
```

---

## 2. Centralized Business Logic

Rules stay inside DB.

Example:

- salary calculations
    
- tax logic
    
- banking transfers
    

All applications use same logic.

---

## 3. Security

Users can get permission to execute procedure without accessing tables directly.

Example:

```sql
GRANT EXECUTE ON PROCEDURE transfer_money TO app_user;
```

But:

- no direct table access
    
- safer
    

---

## 4. Transactions Become Easier

```sql
START TRANSACTION;

-- multiple operations

COMMIT;
```

All inside one procedure.

---

# Stored Procedure vs Normal Query

|Normal Query|Stored Procedure|
|---|---|
|Sent every time|Stored in DB|
|Parsed every time|Precompiled|
|More network calls|Fewer calls|
|Logic in app|Logic in DB|
|Harder reuse|Reusable|

---

# Example Using Transactions

```sql
DELIMITER //

CREATE PROCEDURE place_order(
    IN product_id INT,
    IN qty INT
)
BEGIN

    DECLARE stock_count INT;

    START TRANSACTION;

    SELECT stock
    INTO stock_count
    FROM products
    WHERE id = product_id;

    IF stock_count >= qty THEN

        UPDATE products
        SET stock = stock - qty
        WHERE id = product_id;

        INSERT INTO orders(product_id, quantity)
        VALUES(product_id, qty);

        COMMIT;

    ELSE
        ROLLBACK;
    END IF;

END //

DELIMITER ;
```

---

# Very Important Concept

Stored procedures run:

```text
INSIDE DATABASE ENGINE
```

Not inside Java.

Meaning:

- faster data operations
    
- less network overhead
    
- DB handles execution directly
    

---

# How Java Calls Stored Procedure

Using Spring Boot + JDBC:

```java
CallableStatement stmt =
connection.prepareCall("{call get_user_by_id(?)}");

stmt.setInt(1, 5);

ResultSet rs = stmt.executeQuery();
```

---

# Spring Boot Example

Using `@Procedure`

```java
@Repository
public interface UserRepository extends JpaRepository<User, Integer> {

    @Procedure(procedureName = "get_user_by_id")
    User getUserById(Integer userId);
}
```

---

# Interview Answer

## What is a Stored Procedure?

A stored procedure is a precompiled collection of SQL statements stored in the database that can be executed repeatedly to perform specific business operations.

---

## Why Use It?

- Better performance
    
- Reduced network calls
    
- Centralized business logic
    
- Improved security
    
- Easier transaction handling
    

---

# Common Real-World Use Cases

|Domain|Use Case|
|---|---|
|Banking|Money transfer|
|E-commerce|Place order|
|Payroll|Salary calculation|
|Hospital|Billing|
|Logistics|Shipment processing|

---

# Important Drawbacks

Stored procedures are not always perfect.

## Problems

### 1. Vendor Lock-in

MySQL syntax differs from:

- PostgreSQL
    
- Oracle Database
    
- Microsoft SQL Server
    

Migration becomes hard.

---

### 2. Harder Version Control

Application code:

- Git friendly
    

DB procedures:

- harder to track/change
    

---

### 3. Debugging Is Painful

Debugging SQL procedures is harder than debugging Java code.

---

### 4. Business Logic Split

Some logic in:

- Java
    
- DB
    

Can become messy.

---

# Modern Architecture Trend

Nowadays many microservice systems prefer:

```text
Business logic in application layer
```

instead of DB procedures.

Because:

- easier scaling
    
- easier testing
    
- language flexibility
    

But stored procedures are STILL heavily used in:

- banking
    
- enterprise ERP
    
- legacy systems
    
- reporting systems
    
- high-performance DB operations
    

---

# Simple Mental Model

Stored Procedure is basically:

```text
A reusable database-side function containing SQL + logic
```

similar to:

```java
public void placeOrder() {
   // logic
}
```

but running inside database itself.