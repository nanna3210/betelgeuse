---
notion_page_id: 3f5db6aa-17a8-8175-8770-ce3b9c47c584
---
Got it, Nav — let’s walk through a **full code example** that shows how overriding only `equals()` breaks idempotency in a microservices cache, and how fixing `hashCode()` solves it.

---

## ❌ Broken Version (only `equals()` overridden)

```java
import java.util.*;

class Payment {
    private final String id;

    Payment(String id) { this.id = id; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Payment)) return false;
        Payment other = (Payment) o;
        return Objects.equals(this.id, other.id);
    }

    // ❌ hashCode not overridden
}

public class IdempotencyBug {
    public static void main(String[] args) {
        Map<Payment, String> idempotencyCache = new HashMap<>();

        Payment p1 = new Payment("TXN123");
        idempotencyCache.put(p1, "processed");

        // New object with same logical ID
        Payment p2 = new Payment("TXN123");

        System.out.println("Equals? " + p1.equals(p2)); // true
        System.out.println("Cache hit? " + idempotencyCache.get(p2)); // ❌ null (MISS)
    }
}
```

### 🔥 Output

```
Equals? true
Cache hit? null
```

- Even though `equals()` says they’re equal, the default `hashCode()` differs.
- `HashMap` puts them in different buckets → cache miss.
- In microservices, this means **duplicate payment/order processing**.

---

## ✅ Fixed Version (both overridden)

```java
import java.util.*;

class Payment {
    private final String id;

    Payment(String id) { this.id = id; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Payment)) return false;
        Payment other = (Payment) o;
        return Objects.equals(this.id, other.id);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id); // ✅ consistent with equals
    }
}

public class IdempotencyFixed {
    public static void main(String[] args) {
        Map<Payment, String> idempotencyCache = new HashMap<>();

        Payment p1 = new Payment("TXN123");
        idempotencyCache.put(p1, "processed");

        Payment p2 = new Payment("TXN123");

        System.out.println("Equals? " + p1.equals(p2)); // true
        System.out.println("Cache hit? " + idempotencyCache.get(p2)); // ✅ "processed"
    }
}
```

### ✅ Output

```
Equals? true
Cache hit? processed
```

- Both `equals()` and `hashCode()` align.
- Keys land in the same bucket.
- Cache hit → **idempotency preserved** → no duplicate payments/orders.

---

### 🧠 Takeaway

- **Always override `equals()` and `hashCode()` together.**
- In microservices, failing to do so breaks idempotency caches → duplicate side effects.
- This is why frameworks like Lombok (`@EqualsAndHashCode`) or IDE auto-generation are so useful.

---

Would you like me to **draw a side-by-side diagram** of the cache buckets (broken vs fixed) so you can visually see how the same logical key either splits into two buckets or unifies into one?