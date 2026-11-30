---
notion_page_id: 3f5db6aa-17a8-8155-ad49-f54abf447157
---
Yes 👍

In **Spring Data JPA (and JPA in general)**, if you use an `@Embeddable` class (for example, as a **composite key** with `@EmbeddedId`), you **should override `equals()` and `hashCode()`**.

### Why?

- JPA entities are usually stored in **collections** like `Set` or tracked by the persistence context (which internally relies on `equals()` and `hashCode()` to identify objects).
    
- Without proper implementations, you can run into subtle bugs — like duplicate entries in a `Set`, or the persistence context failing to recognize two objects as the same key.
    
- The JPA specification **explicitly recommends** overriding them for primary key classes (`@IdClass` or `@EmbeddedId`).
    

### Example:

```java
@Embeddable
public class OrderId implements Serializable {

    private Long customerId;
    private Long productId;

    public OrderId() {}

    public OrderId(Long customerId, Long productId) {
        this.customerId = customerId;
        this.productId = productId;
    }

    // getters and setters

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof OrderId)) return false;
        OrderId that = (OrderId) o;
        return Objects.equals(customerId, that.customerId) &&
               Objects.equals(productId, that.productId);
    }

    @Override
    public int hashCode() {
        return Objects.hash(customerId, productId);
    }
}
```

### ⚠️ Key Points

- Use **all fields that make up the key** inside `equals()` and `hashCode()`.
    
- Avoid using mutable fields (values that can change after persisting).
    
- Always implement `Serializable` for `@Embeddable` ID classes.
    

---

👉 If your `@Embeddable` is **not used as a primary key** (just a value object embedded in an entity), overriding `equals()` and `hashCode()` is **still recommended**, but not strictly required — unless you plan to put entities in Sets/Maps where the embeddable affects identity.

Do you want me to also explain the **difference between `@EmbeddedId` and `@IdClass`** in this context?