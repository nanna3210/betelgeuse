---
notion_page_id: 3f5db6aa-17a8-81b6-9164-f38694c07824
---
Great topic — Composite Primary Keys show up in **real enterprise schemas** and interviews a lot 🔥  
Let’s make this Obsidian-ready.

---

# 🧠 Topic: Composite Primary Key in JPA / Hibernate

## 1️⃣ What Is This?

A **Composite Primary Key** is a primary key made of **two or more columns** instead of a single ID.

Example:

```
order_id + product_id  → uniquely identifies an order item
```

---

## 2️⃣ Why Is It Used? (Problem It Solves)

Sometimes **one column isn’t enough** to uniquely identify a row.

You use composite keys when:

- The identity is naturally based on multiple fields
    
- You want to enforce real-world uniqueness rules
    

---

## 3️⃣ Core Idea in One Line

> A composite key combines multiple columns to uniquely identify a database row.

---

## 4️⃣ How It Works (Step-by-Step)

1. You define a separate key class
    
2. That class contains all key fields
    
3. Hibernate uses those fields together as the primary key
    

---

## 5️⃣ 🗺 Mermaid Diagram — Concept

```mermaid
erDiagram
    ORDER ||--o{ ORDER_ITEM : contains
    PRODUCT ||--o{ ORDER_ITEM : includes

    ORDER_ITEM {
        Long order_id PK
        Long product_id PK
        int quantity
    }
```

`order_id + product_id` together form the key.

---

# 🧩 Two Ways to Define Composite Keys in JPA

---

## 6️⃣ Method 1: `@EmbeddedId` (Recommended)

### Step 1 — Create Key Class

```java
@Embeddable
public class OrderItemId implements Serializable {

    private Long orderId;
    private Long productId;

    // equals() and hashCode() REQUIRED
}
```

---

### Step 2 — Use in Entity

```java
@Entity
public class OrderItem {

    @EmbeddedId
    private OrderItemId id;

    private int quantity;
}
```

---

## 7️⃣ Method 2: `@IdClass` (Older Style)

### Step 1 — Key Class

```java
public class OrderItemId implements Serializable {
    private Long orderId;
    private Long productId;
}
```

### Step 2 — Entity

```java
@Entity
@IdClass(OrderItemId.class)
public class OrderItem {

    @Id
    private Long orderId;

    @Id
    private Long productId;

    private int quantity;
}
```

---

## 8️⃣ Real-Time Example

### Shopping Cart

Each cart item is uniquely identified by:

```
user_id + product_id
```

A user cannot have the same product twice — quantity is updated instead.

---

## 🏭 Real-Time Use Cases

|Scenario|Composite Key|
|---|---|
|Order items|order_id + product_id|
|Student course enrollment|student_id + course_id|
|User roles|user_id + role_id|

---

## ⚖️ `@EmbeddedId` vs `@IdClass`

|Feature|@EmbeddedId|@IdClass|
|---|---|---|
|Code Style|Object-based|Field-based|
|Readability|Cleaner|Slightly verbose|
|Best Practice|✅ Preferred|Legacy support|

---

## ⚠️ Common Mistakes

❌ Not implementing `equals()` and `hashCode()`  
❌ Using composite keys when a surrogate key would be simpler  
❌ Forgetting to make key class `Serializable`

---

## ✅ Best Practices

✔ Use composite key only if it represents real business identity  
✔ Prefer `@EmbeddedId`  
✔ Always override `equals()` and `hashCode()`

---

## 🎯 Interview-Ready Answer

> “A composite primary key consists of multiple columns that together uniquely identify a row. In JPA, it can be implemented using @EmbeddedId or @IdClass, with @EmbeddedId being the preferred modern approach.”

---

## 📝 Quick Revision Notes

- Multiple columns = one primary key
    
- Use `@EmbeddedId` or `@IdClass`
    
- Key class must be Serializable
    
- Must implement equals() & hashCode()
    
- Used in join tables and many-to-many relationships
    

---

Next logical topic in this flow:  
👉 Difference between Composite Key vs Surrogate Key