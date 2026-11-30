---
notion_page_id: 3f5db6aa-17a8-8119-81a5-e39f69d70da7
---
Perfect 🔥  
Now we go into **Composite Primary Keys in JPA** — specifically `@EmbeddedId`.

This is an advanced but very important topic.

---

# 🧠 When Do We Need Composite Keys?

Normally:

```java
@Id
@GeneratedValue
private Long id;
```

But sometimes business logic requires:

```text
OrderItem
→ order_id
→ product_id
```

Both together uniquely identify the row.

That’s a **composite primary key**.

---

# 🧩 Two Ways to Define Composite Key

```text
1️⃣ @EmbeddedId  (recommended)
2️⃣ @IdClass      (older style)
```

We focus on `@EmbeddedId`.

---

# 1️⃣ Step 1: Create Key Class

The key class must:

- Be `@Embeddable`
    
- Implement `Serializable`
    
- Override `equals()` and `hashCode()`
    

---

## 📄 `OrderItemId.java`

```java
@Embeddable
public class OrderItemId implements Serializable {

    private Long orderId;
    private Long productId;

    public OrderItemId() {}

    public OrderItemId(Long orderId, Long productId) {
        this.orderId = orderId;
        this.productId = productId;
    }

    // getters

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

# 2️⃣ Step 2: Use `@EmbeddedId` in Entity

## 📄 `OrderItem.java`

```java
@Entity
public class OrderItem {

    @EmbeddedId
    private OrderItemId id;

    private Integer quantity;
}
```

---

# 📊 Database Structure

```sql
order_item
--------------------------------
order_id | product_id | quantity
```

Primary key = `(order_id, product_id)`

---

# 🧠 Important Rule

```text
@EmbeddedId
= entire primary key object
```

There is NO separate `@Id`.

---

# 3️⃣ Saving Entity

```java
OrderItemId id =
    new OrderItemId(1L, 100L);

OrderItem item = new OrderItem();
item.setId(id);
item.setQuantity(2);

orderItemRepository.save(item);
```

---

# 4️⃣ Querying With EmbeddedId

## Find by full key

```java
orderItemRepository.findById(
    new OrderItemId(1L, 100L)
);
```

---

## JPQL Query

```java
@Query("""
    SELECT oi
    FROM OrderItem oi
    WHERE oi.id.orderId = :orderId
""")
List<OrderItem> findByOrderId(@Param("orderId") Long orderId);
```

Notice:

```text
oi.id.orderId
```

We navigate inside the embedded key.

---

# 🔥 Common Mistake

Forgetting to override:

```text
equals()
hashCode()
```

This causes:

- Cache issues
    
- Persistence context bugs
    
- Duplicate detection problems
    

Very common interview trap.

---

# 🧩 Composite Key with Relationships (Advanced)

Sometimes key contains foreign keys:

```java
@Embeddable
public class EnrollmentId implements Serializable {

    private Long studentId;
    private Long courseId;
}
```

Entity:

```java
@Entity
public class Enrollment {

    @EmbeddedId
    private EnrollmentId id;

    @MapsId("studentId")
    @ManyToOne
    private Student student;

    @MapsId("courseId")
    @ManyToOne
    private Course course;
}
```

This is advanced but powerful.

---

# 🧠 @EmbeddedId vs @IdClass

|Feature|@EmbeddedId|@IdClass|
|---|---|---|
|Cleaner|✅|❌|
|Key object|Single field|Separate fields|
|Recommended|✅|❌|
|More readable|✅|❌|

---

# 🧠 Mental Model

```text
@EmbeddedId
= primary key as value object
```

---

# 🎯 Interview-Ready Answer

> `@EmbeddedId` is used to define composite primary keys in JPA using an embeddable class. The key class must implement `Serializable` and override `equals()` and `hashCode()`. It allows modeling multi-column primary keys cleanly as a value object.

---

# 📌 Common & Tricky Interview Questions

### ❓ Why must key class implement Serializable?

➡️ Required by JPA specification.

### ❓ Why override equals and hashCode?

➡️ Needed for persistence context identity management.

### ❓ Which is better: @IdClass or @EmbeddedId?

➡️ @EmbeddedId.

### ❓ Can EmbeddedId contain relationships?

➡️ Yes, with `@MapsId`.

### ❓ When should you avoid composite keys?

➡️ When simple surrogate key is sufficient.

---

# 🚀 Next Advanced Topics

You’re now in serious Hibernate territory.

Choose next:

1️⃣ `@Version` (Optimistic Locking)  
2️⃣ Cascade types & orphan removal  
3️⃣ Transaction isolation levels

Say `next 1`, `next 2`, or `next 3` 🔥