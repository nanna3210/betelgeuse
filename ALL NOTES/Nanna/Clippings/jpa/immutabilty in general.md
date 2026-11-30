---
notion_page_id: 3f5db6aa-17a8-8133-93b1-cbeb08becab6
---
# The Complete Guide to Immutability in Java — Manual Ways, Rankings, and WHY

You're right — I skipped the **manual** ways. Let me give you the full picture: **every way**, **ranked best to worst**, **with scenario-by-scenario recommendations**, and finally **the deep "WHY"**.

---

# Part 1: ALL Ways to Make a Class Immutable

## 🧱 Category A — Manual (No Frameworks, Pure Java)

### A1. Manual immutable class (the classic way)

```java
public final class Customer {
    private final Long id;
    private final String name;
    private final List<String> tags;

    public Customer(Long id, String name, List<String> tags) {
        this.id = id;
        this.name = name;
        this.tags = List.copyOf(tags);   // defensive copy!
    }

    public Long getId() { return id; }
    public String getName() { return name; }
    public List<String> getTags() { return tags; }   // already immutable copy

    // no setters
}
```

**Four rules to make it truly immutable:**
1. `final class` — prevents subclassing (which could add mutable state)
2. All fields `private final`
3. **Defensive copy** of mutable inputs (lists, maps, arrays, dates)
4. No setters — only getters

**Pros:**
- ✅ True immutability, thread-safe by construction
- ✅ Works everywhere — DTOs, entities, configs, caches
- ✅ Can be a JPA `@Entity` (with a no-arg constructor trick)
- ✅ Zero dependencies

**Cons:**
- ❌ Lots of boilerplate
- ❌ Must remember defensive copies — easy to forget
- ❌ No `equals`/`hashCode`/`toString` for free

---

### A2. Manual + Builder pattern

```java
public final class Customer {
    private final Long id;
    private final String name;
    private final List<String> tags;

    private Customer(Builder b) {
        this.id = b.id;
        this.name = b.name;
        this.tags = List.copyOf(b.tags);
    }

    public static Builder builder() { return new Builder(); }

    public static class Builder {
        private Long id;
        private String name;
        private List<String> tags = new ArrayList<>();

        public Builder id(Long id) { this.id = id; return this; }
        public Builder name(String name) { this.name = name; return this; }
        public Builder tag(String tag) { this.tags.add(tag); return this; }

        public Customer build() { return new Customer(this); }
    }

    // getters only
}
```

**Pros:** ✅ Readable for classes with many fields
**Cons:** ❌ More code, harder to misuse but verbose
## 6. This gives you immutability

The builder itself is mutable:

```
Builder
├── name  → can change
├── tags → can change

```

But the final object can be immutable:

```
User
├── final name
├── final tags

```

That's why you'll often see:

```
Builder = mutable
User    = immutable
```

This is one of the most important ideas behind the pattern.

---

### A3. Copy-with-methods (functional style)

```java
public final class Customer {
    private final Long id;
    private final String name;

    // constructor, getters...

    public Customer withName(String newName) {
        return new Customer(this.id, newName);
    }
}
```

**Pros:** ✅ Elegant for "updates" — creates a new instance
**Cons:** ❌ Boilerplate grows with field count

---

### A4. Static factory (single instance / singleton)

```java
public final class Money {
    public static final Money ZERO = new Money(BigDecimal.ZERO, "USD");
    // ...
}
```

**Pros:** ✅ Memory-efficient for repeated values
**Cons:** ❌ Only good for specific cases

---

## 🛠️ Category B — Lombok

### B1. Lombok `@Value`

```java
@Value
public class Customer {
    Long id;
    String name;
}
```

Lombok generates: `final class`, `private final` fields, constructor, getters, `equals`, `hashCode`, `toString`. **No setters.**

**Pros:**
- ✅ Almost as concise as records
- ✅ Works on Java 8+
- ✅ Can be a JPA entity (with `@Builder` + `@AllArgsConstructor` tricks)

**Cons:**
- ❌ Lombok dependency
- ❌ IDE plugin required
- ❌ Debugging generated code can be tricky

### B2. Lombok `@Data` → ❌ NOT immutable

Just to be clear: `@Data` generates setters. **Not immutable.** Some juniors confuse these.

### B3. Lombok `@Builder` + `@Value`

Best of both — concise immutability + flexible construction.

---

## ☕ Category C — Java Records (Java 14+)

```java
public record Customer(Long id, String name) { }
```

The compiler generates:
- `final class`
- `private final` fields
- Canonical constructor
- Accessors (`id()`, `name()` — not `getId()`)
- `equals`, `hashCode`, `toString`

**Pros:**
- ✅ **Least boilerplate** of all
- ✅ True immutability, thread-safe
- ✅ No external dependency
- ✅ Great for DTOs, Kafka messages, projections
- ✅ Pattern matching support

**Cons:**
- ❌ **Cannot be a JPA `@Entity`** (JPA needs no-arg constructor + mutable fields)
- ❌ Cannot extend or be extended
- ❌ No flexible construction (must use canonical constructor)
- ❌ Not great for objects with 10+ fields (constructor explosion)

---

## 🔒 Category D — JPA / Hibernate Specific

### D1. `@Immutable` (Hibernate)

Already covered earlier. Read-only entity.

### D2. `@Column(updatable = false)`

Per-column protection. Combine with `@Immutable` for defense-in-depth.

### D3. Read-only transactions

```java
@Transactional(readOnly = true)
public List<Customer> findAll() { ... }
```

Sets Hibernate's `FlushMode` to `MANUAL` → no dirty checking updates.

### D4. Projections (Spring Data)

```java
public interface CustomerView {
    Long getId();
    String getName();
}
```

Returns immutable-by-contract views. Not an entity.

---

## 🌐 Category E — Wire-Level Immutability

### E1. JSON deserialization to immutable objects

Jackson can deserialize into records and `@Value` classes:

```java
public record OrderEvent(String id, BigDecimal amount) { }
```

Works with Kafka, REST, gRPC.

### E2. Avro / Protobuf generated classes

- **Avro**: often generates mutable `SpecificRecord` classes
- **Protobuf**: generates immutable builders by default ✅
- **Thrift**: generates mutable classes

---

# Part 2: Ranking — Best to Worst by Scenario

## Scenario 1: **Kafka message (produce/consume)**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | **Java record** | Perfect for pure data. Jackson serializes/deserializes directly. No boilerplate. |
| 🥈 2 | Lombok `@Value` | Works if you're on Java 8 or need builders |
| 🥉 3 | Manual immutable + Builder | Only if you have custom validation |
| ❌ Avoid | Mutable POJOs | Risk of accidental mutation mid-pipeline |
| ❌ Avoid | JPA entities | Kafka payloads are not DB rows |

**Winner: `record`.** This is the #1 use case for records in enterprise apps.

```java
public record LoanApplicationEvent(
    String eventId,
    Long customerId,
    BigDecimal amount,
    Instant occurredAt
) { }
```

Produce: `kafkaTemplate.send("loan-events", event)`
Consume: `@KafkaListener` receives `LoanApplicationEvent` directly. Zero boilerplate.

---

## Scenario 2: **REST API request/response DTO**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | **Java record** | Clean, minimal, Jackson-friendly |
| 🥈 2 | Lombok `@Value` | If using Java 8 |
| 🥉 3 | Manual immutable class | If you need custom constructors/validation |
| ⚠️ Sometimes | Mutable DTO | Fine for internal admin APIs, but risky |

**Winner: `record`.**

```java
public record CreateLoanRequest(BigDecimal amount, String purpose) { }
public record LoanResponse(String id, String status) { }
```

---

## Scenario 3: **JPA entity**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | Normal mutable `@Entity` + `@Column(updatable=false)` on immutable fields | JPA needs mutability. Protect specific columns. |
| 🥈 2 | `@Immutable` on read-only entities (audit log, snapshot) | Saves dirty checking |
| 🥉 3 | Manual immutable class as `@Embeddable` | For value objects (Money, Address) |
| ❌ **Avoid** | Java `record` as `@Entity` | **Not supported** by JPA |
| ⚠️ Tricky | Lombok `@Value` as `@Entity` | Possible but breaks JPA conventions |

**Winner: mutable entity + targeted immutability.**

```java
@Entity
public class Customer {
    @Id
    @Column(updatable = false)
    private Long id;

    @Column(updatable = false)
    private Instant createdAt;

    private String name;   // mutable

    // JPA needs no-arg constructor
    protected Customer() { }
}
```

---

## Scenario 4: **Value object (Money, Email, PhoneNumber)**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | **Java record** | Natural fit — value objects ARE tuples |
| 🥈 2 | Manual immutable class | If you need validation in constructor |
| 🥉 3 | Lombok `@Value` | Legacy Java 8 code |

**Winner: `record` or manual with validation.**

```java
public record Money(BigDecimal amount, Currency currency) {
    public Money {
        if (amount.signum() < 0) throw new IllegalArgumentException();
    }
}
```

---

## Scenario 5: **Cached objects (Redis, Caffeine)**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | **Java record** | Safe to share across threads. Jackson-serializable to Redis. |
| 🥈 2 | Lombok `@Value` | Same idea |
| 🥉 3 | Manual immutable | Fine |
| ❌ Avoid | Mutable entities | Danger: someone mutates cached object → cache now corrupt |

**Winner: `record`.** Redis serialization loves records.

---

## Scenario 6: **Concurrent in-memory state (shared across threads)**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | **Java record** or manual final class | Thread-safe by construction |
| 🥈 2 | Lombok `@Value` | Same guarantee |
| ❌ Avoid | Mutable | Race conditions |

**Winner: record / manual immutable.** Zero synchronization needed.

---

## Scenario 7: **Audit log entity**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | `@Entity @Immutable` + manual immutable class with `updatable=false` | Defense-in-depth |
| 🥈 2 | `@Entity @Immutable` alone | Simple |
| ❌ Avoid | Plain entity | Can be mutated by mistake |

---

## Scenario 8: **Config classes (`@ConfigurationProperties`)**

| Rank | Approach | Why |
|---|---|---|
| 🥇 **1** | `@ConfigurationProperties` + `record` (Spring Boot 3+) | Fully immutable config |
| 🥈 2 | Manual immutable class | Same idea |
| ❌ Avoid | Mutable `@ConfigurationProperties` | Someone can mutate config at runtime |

```java
@ConfigurationProperties(prefix = "loan")
public record LoanProperties(BigDecimal maxAmount, Duration window) { }
```

---

## 🏆 Master Ranking Table — Which Wins When?

| Scenario | Winner | Runner-up | Avoid |
|---|---|---|---|
| **Kafka payload** | `record` | Lombok `@Value` | Mutable POJO |
| **REST DTO** | `record` | Lombok `@Value` | Mutable POJO |
| **JPA entity** | Mutable + `updatable=false` | `@Immutable` | `record` |
| **Value object** | `record` (with validation) | Manual immutable | Mutable |
| **Cache value** | `record` | Lombok `@Value` | Entity |
| **Concurrent state** | `record` / manual final | Lombok `@Value` | Mutable |
| **Audit log** | `@Entity @Immutable` | Manual + `updatable=false` | Plain entity |
| **Config** | `record` + `@ConfigurationProperties` | Manual immutable | Mutable |
| **Java 8 project** | Lombok `@Value` | Manual final class | — |

---

# Part 3: WHY CARE About Immutability?

Now the **real question**. Why all this effort? What breaks without it?

## 🔥 Problem 1: **Shared mutable state → race conditions**

```java
public class Order {
    private BigDecimal total = BigDecimal.ZERO;

    public void addItem(BigDecimal price) {
        total = total.add(price);   // ❌ not atomic
    }
}
```

Two threads call `addItem` simultaneously:
- Both read `total = 100`
- Both compute `100 + 50 = 150`
- Both write `150` — **one addition is lost**

**With immutable:**

```java
public record Order(BigDecimal total) {
    public Order addItem(BigDecimal price) {
        return new Order(total.add(price));   // ✅ new object, no shared state
    }
}
```

No race. **Zero synchronization needed.**

---

## 🔥 Problem 2: **Accidental mutation deep in the call stack**

```java
public void processOrder(Order order) {
    validate(order);
    calculateTax(order);     // ❌ this method mutates order!
    save(order);             // ❌ now it saves a wrong order
}
```

The `processOrder` method doesn't know that `calculateTax` mutates its input. **Silent bug.**

**With immutable:** `calculateTax` **cannot** mutate `order`. If it wants to change something, it must return a new object — which the caller must explicitly use.

---

## 🔥 Problem 3: **Cache corruption**

```java
Customer cached = cache.get("customer:101");
cached.setName("Hacker");     // ❌ cached object is now corrupted
// Every subsequent read of this cache returns the hacked name
```

**With immutable:** `setName` doesn't exist. Compiler error. Cache stays clean.

---

## 🔥 Problem 4: **HashMap/HashSet keys breaking**

```java
Map<Customer, Order> orders = new HashMap<>();
Customer c = new Customer(101L, "Alice");
orders.put(c, order);         // stored under hashCode X

c.setName("Bob");             // ❌ hashCode changes
orders.get(c);                // returns null — cannot find it!
```

**With immutable:** hashCode never changes. Maps always work.

---

## 🔥 Problem 5: **Thread safety of lazy initialization**

```java
public class Config {
    private Map<String, String> props;   // ❌ mutable, needs synchronization

    public Map<String, String> getProps() {
        if (props == null) {
            props = load();
        }
        return props;   // caller can mutate this map!
    }
}
```

**With immutable:**

```java
public record Config(Map<String, String> props) {
    public Config {
        props = Map.copyOf(props);   // ✅ immutable copy
    }
}
```

No synchronization needed. Caller cannot mutate the internal map.

---

## 🔥 Problem 6: **Debugging nightmares**

Mutable objects mean **state can change anywhere, anytime**. When a bug appears:

- Who changed this field?
- When?
- From which thread?

**With immutable:** state is set once, at construction. The bug is either in the constructor or in the code that **creates** the object. Debugging surface shrinks dramatically.

---

## 🔥 Problem 7: **Domain integrity**

```java
public class Money {
    private BigDecimal amount;   // ❌ anyone can set negative
    public void setAmount(BigDecimal a) { this.amount = a; }
}

Money m = new Money("USD", BigDecimal.TEN);
m.setAmount(new BigDecimal("-100"));   // money can now be negative!
```

**With immutable + validation in constructor:**

```java
public record Money(BigDecimal amount, Currency ccy) {
    public Money {
        if (amount.signum() < 0) throw new IllegalArgumentException();
    }
}
```

**Rule enforced once, forever.** Cannot be violated.

---

## 📊 Summary: Why Immutability Matters

| Problem | Mutable | Immutable |
|---|---|---|
| Race conditions | Manual sync | Free |
| Accidental mutation | Silent bug | Compile error |
| Cache corruption | Possible | Impossible |
| HashMap key safety | Broken | Safe |
| Thread-safe lazy init | Needs `synchronized` | Free |
| Debugging | Hard | Easy |
| Domain invariants | Runtime checks | Constructor-enforced |
| Concurrency bugs | Common | Eliminated |

---

## 🍞 Bakery Analogy

- **Mutable object** = a **whiteboard** on the kitchen wall. Anyone can erase anything. When something's wrong, you don't know who wrote it.
- **Immutable object** = a **printed receipt**. Once printed, it's final. If someone wants a "different" receipt, they must print a new one. **You always know what's on it, and it never lies.**

---

## 🎯 Final Answer Summary

### For Kafka / DTOs / value objects / caches / config:
> **Use Java records.** Best tool for the job. Zero boilerplate. Immutable by design.

### For JPA entities:
> **Use mutable entity + `updatable = false` + `@Immutable` for read-only entities.** Records cannot be JPA entities.

### For Java 8 projects:
> **Use Lombok `@Value`.**

### For audit logs / ledgers / snapshots:
> **Use `@Immutable` + `updatable = false` + no setters.** Defense in depth.

### For shared mutable state across threads:
> **Use immutable classes always.** Zero tolerance for mutability here.

### Why care at all?
> Because mutable state causes **race conditions, silent bugs, cache corruption, broken maps, and debugging nightmares** — and immutable objects make all of these **impossible by construction**.

---

Would you like me to now show the **complete `record` + Kafka + Jackson setup** — producer, consumer, serialization config, and error handling — end to end? That's the single most common enterprise use of records today.