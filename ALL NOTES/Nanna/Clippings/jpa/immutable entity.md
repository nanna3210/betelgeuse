# `@Entity` + `@Immutable` — Enterprise Use Cases

`@Immutable` is Hibernate's way of saying: **"This entity is read-only. Never allow updates."**

Combine it with `@Entity` and you get a **mapped table in the DB that Hibernate treats as write-protected**. Let me show the real enterprise use cases.

---

## 🧠 What `@Immutable` Actually Does

| Behavior | Normal `@Entity` | `@Entity @Immutable` |
|---|---|---|
| SELECT | ✅ Works | ✅ Works |
| INSERT | ✅ Works | ⚠️ Allowed **only via raw SQL / native query** — Hibernate ignores it on `save()` |
| UPDATE | ✅ Works | ❌ **Silently ignored** (no error, just skipped) |
| DELETE | ✅ Works | ❌ **Silently ignored** |
| Dirty checking | ✅ Runs on every field | ❌ **Completely skipped** (performance gain) |
| First-level cache | Tracks changes | Read-only snapshot |

**Key behavior:** If you try to `save()` a changed immutable entity, Hibernate **silently does nothing**. No exception. No warning. This is intentional — the entity is meant to never change.

---

## 🎯 The 6 Enterprise Use Cases

### 1. **Audit Logs / Event Sourcing**

```java
@Entity
@Immutable
@Table(name = "audit_log")
public class AuditLog {

    @Id
    @GeneratedValue
    private Long id;

    private String eventType;
    private Long userId;
    private String payload;
    private Instant createdAt;

    // Only getters, no setters
}
```

**Why immutable?**
- Audit logs must **never be modified**. Ever. That's the whole point of an audit trail.
- Compliance (RBI, SEBI, GDPR, SOX) requires **tamper-proof** records.
- If a developer accidentally writes `auditLog.setPayload("hacked")` and saves → **Hibernate ignores it silently**.

**Enterprise examples:** Banking transaction logs, KYC history, login attempts, permission changes.

---

### 2. **Financial Transactions / Ledger Entries**

```java
@Entity
@Immutable
@Table(name = "ledger_entry")
public class LedgerEntry {

    @Id
    private UUID transactionId;

    private Long accountId;
    private BigDecimal amount;
    private Instant postedAt;
    private String reference;
}
```

**Why immutable?**
- A **posted** transaction in a banking ledger is **legally final**.
- Corrections happen via **reversal entries**, not by editing the original.
- Double-entry bookkeeping treats entries as append-only.

**Rule:** Anything that represents **"money already moved"** should be immutable.

---

### 3. **Reference / Master Data (Config, Lookup Tables)**

```java
@Entity
@Immutable
@Table(name = "country")
public class Country {

    @Id
    private String code;        // "IN", "US"
    private String name;
    private String currency;
}
```

**Why immutable?**
- Countries, currencies, tax brackets, ISO codes rarely change.
- When they do, they're changed via **migrations**, not runtime.
- Marking them immutable → **huge performance gain** (no dirty checking).

**Other examples:** product categories, status codes, interest rate tables, holiday calendars.

---

### 4. **Historical / Snapshot Data**

```java
@Entity
@Immutable
@Table(name = "customer_snapshot")
public class CustomerSnapshot {

    @Id
    private Long snapshotId;

    private Long customerId;
    private String name;
    private String address;
    private Instant snapshotAt;
}
```

**Why immutable?**
- Used for **point-in-time** queries: *"What did this customer look like on Jan 1?"*
- The whole point is that the snapshot **never changes** — otherwise it's not a snapshot.

**Enterprise examples:** Loan application snapshots, insurance policy versions, e-commerce order line items.

---

### 5. **Read Models / CQRS Query Side**

```java
@Entity
@Immutable
@Table(name = "customer_summary_view")
public class CustomerSummaryView {

    @Id
    private Long customerId;

    private String fullName;
    private BigDecimal totalSpend;
    private Instant lastUpdated;
}
```

**Why immutable?**
- In **CQRS**, the query side is **derived** from events on the write side.
- You never update it directly — it's rebuilt from events.
- Immutable → can't accidentally write to the read model.

**Note:** For pure read-only views, consider `@Subselect` or Spring Data projections instead. `@Immutable` is for when you *do* want an entity, just read-only.

---

### 6. **Immutability as a Performance Optimization**

This is the **underrated** use case. Even for tables that **do** change, wrapping hot read-only entities as `@Immutable` (on a projection or a read-only copy) can be a big win.

**What Hibernate skips for immutable entities:**
- Dirty checking on every flush
- Generating UPDATE SQL
- Snapshot copy for change detection
- Cascading updates

**In a system with 10,000 entities loaded per second, this can cut CPU by 30–50%.**

---

## 📊 When to Use `@Immutable` — Decision Table

| Scenario | Use `@Immutable`? |
|---|---|
| Audit log | ✅ **Yes** |
| Ledger entry | ✅ **Yes** |
| Country / currency / status codes | ✅ **Yes** |
| Snapshot / history table | ✅ **Yes** |
| CQRS read model | ✅ **Yes** (or use projections) |
| User profile (name, email) | ❌ No — needs updates |
| Order (before shipment) | ❌ No — status changes |
| Shopping cart | ❌ No — items change |
| Product catalog | ⚠️ Maybe — if you cache it aggressively |

---

## 🎬 Diagram: How Hibernate Treats Them Differently

```mermaid
flowchart TB
    subgraph Normal["Normal @Entity"]
        N1["Load entity"] --> N2["Hibernate takes<br/>a snapshot copy"]
        N2 --> N3["You change a field"]
        N3 --> N4["On flush:<br/>dirty check<br/>compare with snapshot"]
        N4 --> N5["Generate UPDATE SQL"]
        N5 --> N6["Execute on DB"]
    end

    subgraph Immutable["@Entity @Immutable"]
        I1["Load entity"] --> I2["No snapshot copy<br/>(save memory)"]
        I2 --> I3["You change a field"]
        I3 --> I4["On flush:<br/>dirty check SKIPPED"]
        I4 --> I5["No UPDATE SQL generated"]
        I5 --> I6["Nothing sent to DB ✅"]
    end

    style Normal fill:#e6f0ff,stroke:#0066cc
    style Immutable fill:#e6ffe6,stroke:#00aa00
    style I4 fill:#800000,color:#fff
    style I5 fill:#800000,color:#fff
```

---

## ⚠️ The Silent Trap — Read This Twice

```java
AuditLog log = repo.findById(1L).orElseThrow();
log.setPayload("HACKED");     // compiles ✅
repo.save(log);               // runs ✅
                              // ...but NOTHING happens in DB ❌
```

- **No exception.**
- **No warning.**
- **No SQL.**

If you don't know `@Immutable` is there, you'll spend hours wondering why your update didn't stick.

### How to protect yourself:

1. **Remove setters** — make all fields `private final` or provide only getters.
2. **Use Java records** for immutable JPA views (with `@Embeddable` or with Hibernate 6.2+ records support).
3. **Add a comment** on the class:
   ```java
   // IMMUTABLE — updates are silently ignored by Hibernate.
   // To correct data, insert a reversal row instead.
   ```

---

## 🍞 Bakery Analogy

- **Normal entity** = a whiteboard. You write, erase, rewrite. Hibernate tracks every change.
- **`@Immutable` entity** = a **printed receipt**. Once printed, it's final.
  - You can still **read** it (SELECT).
  - You can still **print** it (INSERT, if done via raw SQL).
  - But scribbling on it with a pen → the cashier ignores it. The receipt in the system stays the same.

**Audit logs are receipts. Ledgers are receipts. Country codes are receipts.**

---

## 🎯 Enterprise Example: Bank Transaction Ledger

```java
@Entity
@Immutable
@Table(name = "transaction_ledger",
       indexes = @Index(columnList = "accountId, postedAt"))
public class TransactionLedgerEntry {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, updatable = false)
    private Long accountId;

    @Column(nullable = false, updatable = false)
    private BigDecimal amount;

    @Column(nullable = false, updatable = false)
    private String type;         // DEBIT, CREDIT

    @Column(nullable = false, updatable = false)
    private Instant postedAt;

    @Column(nullable = false, updatable = false)
    private String referenceId;

    // Only getters. No setters. No @Setter (Lombok).
}
```

**Rules encoded in this class:**
- `@Immutable` → Hibernate never generates UPDATE/DELETE for it
- `updatable = false` on every column → even if Hibernate did generate an UPDATE, this column is excluded
- No setters → **compile-time** protection for developers

**Together: defense in depth.**

---

## 📌 One-Line Takeaway

> **`@Entity @Immutable` = "this table is a permanent record."**  
> Use it for **audit logs, ledgers, snapshots, and reference data** — anything that should **never change after creation**. It also **speeds up reads** by skipping dirty checking.

---

Would you like me to show the **full audit-log pattern** with a Spring Data repository, a `@PrePersist` hook to auto-populate `createdAt`, and an admin endpoint that exposes the log? It's the most common enterprise use of `@Immutable`.