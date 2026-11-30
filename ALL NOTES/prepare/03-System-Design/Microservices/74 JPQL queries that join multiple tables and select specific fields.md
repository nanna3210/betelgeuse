---
notion_page_id: 3f5db6aa-17a8-81ce-9f84-f50e916950f5
---
Excellent question, Nanna 🔥 — this is exactly the kind of thing you face when you go beyond simple queries and start writing **custom JPQL queries that join multiple tables and select specific fields**.

Let’s go **step-by-step** so you’ll know **how to return data from multiple tables**, **how to map it**, and **how to use it properly** — with real examples.

---

## 🧩 1. The scenario

Let’s say we have two entities:

```java
@Entity
public class Customer {
    @Id
    private Long id;
    private String name;
    private String email;
}

@Entity
public class Order {
    @Id
    private Long id;
    private Double amount;

    @ManyToOne
    private Customer customer;
}
```

Now, you want a JPQL query that returns **some fields from both `Customer` and `Order`**, like:

- Customer name
    
- Customer email
    
- Order amount
    

But not the full entity objects.

---

## ✅ Option 1: Return `List<Object[]>` (Raw Projection)

### Repository:

```java
@Query("""
       SELECT c.name, c.email, o.amount
       FROM Order o
       JOIN o.customer c
       WHERE o.amount > :amount
       """)
List<Object[]> findCustomerAndOrderInfo(@Param("amount") Double amount);
```

### Usage:

```java
List<Object[]> results = repo.findCustomerAndOrderInfo(1000.0);

for (Object[] row : results) {
    String name = (String) row[0];
    String email = (String) row[1];
    Double amount = (Double) row[2];

    System.out.printf("Customer: %s | Email: %s | Order Amount: %.2f%n", name, email, amount);
}
```

💡 This works fine — but the data is “untyped” and not very clean.

---

## ✅ Option 2: Use a **DTO Projection (Recommended)**

Instead of returning `Object[]`, create a **custom DTO (Data Transfer Object)** to hold your result neatly.

### Step 1: Create a DTO class

```java
package com.example.dto;

public class CustomerOrderInfoDTO {
    private String customerName;
    private String email;
    private Double orderAmount;

    public CustomerOrderInfoDTO(String customerName, String email, Double orderAmount) {
        this.customerName = customerName;
        this.email = email;
        this.orderAmount = orderAmount;
    }

    // getters
    public String getCustomerName() { return customerName; }
    public String getEmail() { return email; }
    public Double getOrderAmount() { return orderAmount; }
}
```

### Step 2: Use the DTO in your JPQL query

```java
@Query("""
       SELECT new com.example.dto.CustomerOrderInfoDTO(c.name, c.email, o.amount)
       FROM Order o
       JOIN o.customer c
       WHERE o.amount > :amount
       """)
List<CustomerOrderInfoDTO> findCustomerOrderDetails(@Param("amount") Double amount);
```

💥 **Key Rule:**  
When using `new com.example.dto.ClassName(...)`, the constructor **must match the fields** selected in order and type.

---

### Step 3: Usage in Service

```java
List<CustomerOrderInfoDTO> data = repo.findCustomerOrderDetails(500.0);

for (CustomerOrderInfoDTO dto : data) {
    System.out.println(dto.getCustomerName() + " | " + dto.getEmail() + " | " + dto.getOrderAmount());
}
```

🧠 Advantages:

- Type-safe
    
- Clean and readable
    
- No casting needed
    
- Perfect for returning responses from REST APIs
    

---

## ✅ Option 3: Use Interface-based Projection (Spring Data Magic)

You don’t even need to write a DTO class with a constructor — Spring can map fields automatically if you use an **interface**.

### Step 1: Create an interface

```java
public interface CustomerOrderProjection {
    String getCustomerName();
    String getEmail();
    Double getOrderAmount();
}
```

### Step 2: Define query with aliases matching the method names

```java
@Query("""
       SELECT c.name AS customerName, c.email AS email, o.amount AS orderAmount
       FROM Order o
       JOIN o.customer c
       WHERE o.amount > :amount
       """)
List<CustomerOrderProjection> findCustomerOrders(@Param("amount") Double amount);
```

### Step 3: Usage

```java
List<CustomerOrderProjection> list = repo.findCustomerOrders(500.0);

for (CustomerOrderProjection p : list) {
    System.out.println(p.getCustomerName() + " - " + p.getOrderAmount());
}
```

💥 Spring automatically maps the result columns to your interface getters using the **aliases**.

---

## ✅ Option 4: Native SQL + `@SqlResultSetMapping` (Advanced)

If your query is too complex (multiple joins, aggregates, DB-specific functions), you can use **native SQL** and **custom mapping**.

```java
@Query(
  value = "SELECT c.name AS customer_name, c.email AS email, o.amount AS amount FROM orders o JOIN customer c ON o.customer_id = c.id",
  nativeQuery = true)
List<Map<String, Object>> findNativeCustomerOrders();
```

Or, define a `@SqlResultSetMapping` on an entity for even more control — but for 90% of cases, JPQL DTO projection is better.

---

## ⚡ Summary

|Approach|Return Type|Type Safe|Easy to Use|Notes|
|---|---|---|---|---|
|`Object[]`|Raw data|❌|⚠️ Okay for quick tests|Manual casting|
|DTO Class|Custom POJO|✅|✅|Most recommended|
|Interface Projection|Interface|✅|✅|Very elegant for read-only|
|Native Query|Entity/DTO/Map|⚠️|❌|Use only for DB-specific logic|

---

## 💡 Pro Tip:

Use DTO projection for **read queries** that join multiple entities.  
Keep entity fetching for **write operations** only — it avoids unnecessary persistence context overhead.

---

Would you like me to show a **full working Spring Boot example** (with entity, repository, DTO, and JPQL query all in one) that returns data from two tables and prints it neatly?  
It’ll help you test it directly in your project.