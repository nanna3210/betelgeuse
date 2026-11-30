---
notion_page_id: 3f5db6aa-17a8-8199-b575-d84687c548ff
---
Yesss this is a **very important JPA interview + real-world mapping topic** 🔥  
Let’s go step-by-step with a **full working example**, _why Serializable is needed_, and _how the data is stored_.

---

# 🧠 Topic: Composite Primary Key — Full Example with `@EmbeddedId`

---

## 1️⃣ What Is This?

A **composite primary key** means **multiple columns together form the primary key**.

Example:  
An order can contain multiple products → each row identified by:

```
order_id + product_id
```

---

## 2️⃣ Why Is It Used?

Because sometimes **business identity naturally depends on multiple fields**, not just one artificial ID.

---

## 3️⃣ Core Idea in One Line

> A composite key combines multiple fields into a single primary key using an embedded key class.

---

## 4️⃣ 🗺 Database Structure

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

---

# 🧩 Step 1 — Create the Key Class

```java
import jakarta.persistence.Embeddable;
import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class OrderItemId implements Serializable {

    private Long orderId;
    private Long productId;

    public OrderItemId() {}

    public OrderItemId(Long orderId, Long productId) {
        this.orderId = orderId;
        this.productId = productId;
    }

    // getters & setters

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof OrderItemId)) return false;
        OrderItemId that = (OrderItemId) o;
        return Objects.equals(orderId, that.orderId) &&
               Objects.equals(productId, that.productId);
    }

    @Override
    public int hashCode() {
        return Objects.hash(orderId, productId);
    }
}
```

---

## ❓ Why Must It Implement `Serializable`?

JPA requires composite key classes to be Serializable because:

1. Hibernate may cache and transfer entity identifiers
    
2. IDs may be used as map keys
    
3. Entities may be stored in distributed caches
    

So the key must be able to be **converted into bytes safely**

---

## ❓ Why `equals()` and `hashCode()`?

Hibernate uses these to:

✔ Compare entity identities  
✔ Manage persistence context  
✔ Detect duplicate keys

Without them → incorrect behavior

---

# 🧩 Step 2 — Create the Entity

```java
import jakarta.persistence.*;

@Entity
public class OrderItem {

    @EmbeddedId
    private OrderItemId id;

    private int quantity;

    public OrderItem() {}

    public OrderItem(OrderItemId id, int quantity) {
        this.id = id;
        this.quantity = quantity;
    }

    // getters & setters
}
```

---

## 🗺 How Hibernate Sees It

```mermaid
flowchart LR
    A[OrderItem Entity] --> B[EmbeddedId Object]
    B --> C[order_id column]
    B --> D[product_id column]
```

---

# 🧩 Step 3 — Database Table

```sql
CREATE TABLE order_item (
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    quantity INT,
    PRIMARY KEY (order_id, product_id)
);
```

---

## 📦 How Data Is Stored

|order_id|product_id|quantity|
|---|---|---|
|1|100|2|
|1|101|1|
|2|100|5|

Primary key = combination of both columns.

---

## 🧩 Step 4 — Saving Data

```java
OrderItemId id = new OrderItemId(1L, 100L);
OrderItem item = new OrderItem(id, 3);

orderItemRepository.save(item);
```

Hibernate executes:

```sql
INSERT INTO order_item (order_id, product_id, quantity)
VALUES (1, 100, 3);
```

---

## 5️⃣ Real-Time Example

Shopping cart:

```
user_id + product_id
```

Each user can have only one row per product.

---

## 🏭 Real-Time Use Cases

|Scenario|Composite Key|
|---|---|
|Order items|order_id + product_id|
|Student enrollment|student_id + course_id|
|User roles|user_id + role_id|

---

## ⚠️ Common Mistakes

❌ Not implementing Serializable  
❌ Forgetting equals/hashCode  
❌ Using composite keys when surrogate key is simpler

---

## ✅ Best Practice

✔ Use composite key only when business identity depends on multiple fields  
✔ Otherwise prefer surrogate key + unique constraint

---

## 🎯 Interview-Ready Answer

> “A composite primary key in JPA is implemented using an @Embeddable key class that implements Serializable and overrides equals and hashCode. Hibernate maps the embedded fields to multiple primary key columns in the database.”

---

## 📝 Quick Revision Notes

- Composite key = multiple columns as PK
    
- Use `@Embeddable` + `@EmbeddedId`
    
- Key class must implement `Serializable`
    
- Must override equals & hashCode
    
- Used for join tables and relationship entities
    

---

Next logical topic:  
👉 `@MapsId` — mapping composite key with relationships