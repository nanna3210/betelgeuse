---
notion_page_id: 3f5db6aa-17a8-8169-bf42-f850fc3f5406
---
# `@CacheEvict`

This is the annotation that **removes data from the cache**.

Many developers initially think:

> Why remove cache?  
> Can't we just use `@CachePut` and update it?

Sometimes yes.

But many real-world scenarios require complete removal.

---

# First Understand the Problem

Suppose cache contains:

```text
customers
    ├── 101 -> Nanna
    ├── 102 -> Ravi
    └── 103 -> John
```

---

A request comes:

```java
getCustomer(101L);
```

Spring returns:

```text
Nanna
```

from cache.

No database hit.

Everything is good.

---

# Now Customer Gets Deleted

Suppose an admin deletes customer 101.

Database:

```text
102 -> Ravi
103 -> John
```

Customer 101 no longer exists.

---

But cache still contains:

```text
customers
    ├── 101 -> Nanna
    ├── 102 -> Ravi
    └── 103 -> John
```

Cache is now lying.

---

Next request:

```java
getCustomer(101L);
```

Spring checks cache.

```text
Cache Hit
```

Returns:

```text
Nanna
```

Even though the customer was deleted from the database.

This is called:

```text
Stale Cache Data
```

---

# Solution

After deleting from DB:

Remove from cache too.

```java
@CacheEvict(
        value = "customers",
        key = "#customerId"
)
public void deleteCustomer(Long customerId) {

    System.out.println("Deleting Customer");

    repository.deleteById(customerId);
}
```

---

# What Happens?

Call:

```java
deleteCustomer(101L);
```

Spring executes method.

```text
Deleting Customer
```

Database:

```text
102 -> Ravi
103 -> John
```

Then Spring removes:

```text
customers
    ├── 102 -> Ravi
    └── 103 -> John
```

Customer 101 removed from cache.

---

Next request:

```java
getCustomer(101L);
```

Flow:

```text
Cache Miss
      ↓
Database Check
      ↓
Not Found
```

Correct behavior.

---

# Why Not Use `@CachePut` Here?

Many people ask this.

Suppose:

```java
@CachePut(
        value = "customers",
        key = "#customerId"
)
public Customer deleteCustomer(Long customerId)
```

What should Spring store?

The customer no longer exists.

Maybe:

```java
null
```

Maybe:

```java
Deleted
```

Maybe:

```java
Empty Object
```

None of these are actual customer data.

The cache entry should disappear completely.

That's exactly what `@CacheEvict` does.

---

# Visualization

Before delete:

```text
Cache
-----
101 -> Nanna
102 -> Ravi
103 -> John
```

Delete customer 101.

After eviction:

```text
Cache
-----
102 -> Ravi
103 -> John
```

Entry physically removed.

---

# `allEntries = true`

Sometimes you don't want to remove one entry.

You want to clear the entire cache.

---

Example:

```java
@CacheEvict(
        value = "customers",
        allEntries = true
)
public void refreshCustomerData() {

}
```

---

Before:

```text
customers
    ├── 101
    ├── 102
    ├── 103
    ├── 104
    └── 105
```

After method:

```text
customers
```

Everything removed.

---
# Why `@CacheEvict` Is Used in Update Methods Too

## 🧠 The Core Idea
`@CacheEvict` does exactly **one** thing:
> **Remove an entry from the cache.**
That's it. It doesn't care **why** you want it removed. Whether you:
- deleted a row from DB
- updated a row from DB
- changed something that makes the cached value **stale**
- did a bulk update affecting many entries
...the action is the same: **invalidate the cached entry so the next read re-fetches fresh data.**
**"Evict" = "invalidate"**, not "delete from DB".

## Example Update Method That Needs `@CacheEvict`
```java
@CacheEvict(value = "customers", key = "#customer.id")
public void updateCustomerEmail(Customer customer) {
    repository.save(customer);
    // also triggers an event, sends email, etc.
}
```
```mermaid
flowchart TB
    Start["updateCustomer(customer)<br/>called with id = 101"] --> Method

    Method["⚙️ Execute method body"] --> SaveDB["💾 repository.save(customer)<br/>DB row updated"]
    SaveDB --> SideEffects["📧 Send email, publish event, etc."]
    SideEffects --> Evict

    Evict["<b>@CacheEvict</b><br/>cache.remove(key = 101)"] --> Done["✅ Method returns"]

    Done --> NextRead["Later: getCustomer(101)<br/>→ cache MISS<br/>→ reloads from DB<br/>→ fresh value ✅"]

    style Evict fill:#800000,color:#fff
    style SaveDB fill:#e6ffe6,stroke:#00aa00
    style NextRead fill:#e6f0ff,stroke:#0066cc
```
Notice:
- Returns `void` → `@CachePut` can't work (would cache `null`)
- Method does **more than just save** (side effects)
- `@CacheEvict` simply removes the old cached value
Next read of `getCustomer(id)` → cache MISS → loads fresh from DB ✅
##  Compare: Delete vs Update with `@CacheEvict`
The flow is **identical** — because the annotation does the same thing.
### Delete flow
```mermaid
flowchart TB
    D1["deleteCustomer(101)"] --> D2["🗑️ repository.deleteById(101)<br/>DB row removed"]
    D2 --> D3["<b>@CacheEvict</b><br/>cache.remove(101)"]
    D3 --> D4["✅ Done"]
    D4 --> D5["Later: getCustomer(101)<br/>→ cache MISS<br/>→ DB returns empty ✅"]

    style D3 fill:#800000,color:#fff
```
### Update flow
```mermaid
flowchart TB
    U1["updateCustomer(101)"] --> U2["✏️ repository.save(customer)<br/>DB row updated"]
    U2 --> U3["<b>@CacheEvict</b><br/>cache.remove(101)"]
    U3 --> U4["✅ Done"]
    U4 --> U5["Later: getCustomer(101)<br/>→ cache MISS<br/>→ DB returns NEW value ✅"]

    style U3 fill:#800000,color:#fff
```
**Same eviction step. Different DB operation. Same correctness guarantee.**

# Real Banking Example

Suppose RBI changes loan rules.

Cache:

```text
loanRules
    ├── Home Loan Rule
    ├── Car Loan Rule
    └── Personal Loan Rule
```

All rules become outdated.

Instead of updating thousands of entries:

```java
@CacheEvict(
        value = "loanRules",
        allEntries = true
)
public void reloadRules() {
}
```

Entire cache cleared.

Fresh rules will be loaded on next requests.
**`@CacheEvict` only clears. It does NOT store. Fresh rules will be stored ONLY if some OTHER cached method (like a `@Cacheable` getter) is called afterwards.**
---
```mermaid
flowchart TB
    subgraph BEFORE["Before reloadRules()"]
        B1["Cache: loanRules<br/>{ rule1: OLD, rule2: OLD, rule3: OLD }"]
    end

    Reload["reloadRules() called"] --> Evict

    Evict["@CacheEvict(allEntries=true)<br/>cache.clear()"] --> After

    subgraph AFTER["After reloadRules()"]
        A1["Cache: loanRules<br/>{ } - EMPTY"]
    end

    After --> NextCall

    NextCall["Next caller:<br/>getLoanRule('rule1')"] --> Check

    Check{"@Cacheable<br/>cache lookup"} -->|MISS| Run["Execute method<br/>load rule1 from DB/source"]
    Run --> Store["Store rule1 in cache"]
    Store --> Return["Return fresh rule1"]

    Check -->|HIT - subsequent calls| Return2["Return cached rule1"]

    style Evict fill:#800000,color:#fff
    style Run fill:#e6ffe6,stroke:#00aa00
    style Store fill:#e6ffe6,stroke:#00aa00
    style A1 fill:#ffe6e6,stroke:#cc0000
```
# `beforeInvocation`

By default:

```java
@CacheEvict
```

works like this:

```text
Execute Method
      ↓
Success
      ↓
Remove Cache
```

---

Example:

```java
@CacheEvict(
        value = "customers",
        key = "#customerId"
)
public void deleteCustomer(Long customerId) {

    repository.deleteById(customerId);
}
```

Flow:

```text
Delete DB Record
      ↓
Success
      ↓
Evict Cache
```

---

# What If Method Fails?

Suppose:

```java
repository.deleteById(customerId);
```

throws exception.

```text
Database Error
```

Then cache is NOT removed.

Because method never completed successfully.

This is actually desirable in most cases.

Database still has data.

Cache should remain.

---

# `beforeInvocation = true`

Sometimes we want eviction regardless of method outcome.

```java
@CacheEvict(
        value = "customers",
        key = "#customerId",
        beforeInvocation = true
)
```

Flow:

```text
Remove Cache
      ↓
Execute Method
```

Now eviction happens first.

---

Example

Cache:

```text
101 -> Nanna
```

Call:

```java
deleteCustomer(101L);
```

Spring:

```text
Remove Cache
      ↓
Execute Delete Logic
```

Even if method throws exception:

```text
Cache already removed
```

---

# When Is This Useful?

Rare.

Usually used when:

```text
Data is extremely sensitive
```

Example:

```text
Authentication Data
OTP Data
Security Tokens
```

You want cache gone immediately.

---

# Real Enterprise Pattern

Read:

```java
@Cacheable(
        value = "customers",
        key = "#id"
)
public Customer getCustomer(Long id)
```

Update:

```java
@CachePut(
        value = "customers",
        key = "#customer.id"
)
public Customer updateCustomer(Customer customer)
```

Delete:

```java
@CacheEvict(
        value = "customers",
        key = "#customerId"
)
public void deleteCustomer(Long customerId)
```

This is the classic CRUD caching pattern.

---

# Full Lifecycle Example

### Step 1

```java
getCustomer(101)
```

Cache Miss.

DB hit.

Stored.

```text
101 -> Nanna
```

---

### Step 2

```java
getCustomer(101)
```

Cache Hit.

No DB call.

---

### Step 3

```java
updateCustomer(101, "Nanna Dash")
```

DB updated.

Cache updated.

```text
101 -> Nanna Dash
```

---

### Step 4

```java
deleteCustomer(101)
```

DB deleted.

Cache entry removed.

```text
(no entry)
```

---

### Step 5

```java
getCustomer(101)
```

Cache Miss.

DB Miss.

Customer not found.

---

# Easy Memory Trick

Think of a library.

### `@Cacheable`

```text
Check shelf first.
If book exists,
don't go to warehouse.
```

---

### `@CachePut`

```text
Always go to warehouse.
Bring latest book.
Replace shelf copy.
```

---

### `@CacheEvict`

```text
Remove book from shelf.
```

---

# Interview Answer

**When should we use `@CacheEvict`?**

`@CacheEvict` is used when cached data becomes invalid and should be removed from the cache. It is commonly used after delete operations or when bulk data changes make existing cache entries stale. It can remove a specific cache entry using a key or clear an entire cache using `allEntries = true`.

---

At this point you've learned the **three most important caching annotations**:

```text
@Cacheable  -> Read from cache
@CachePut   -> Update cache
@CacheEvict -> Remove cache
```

The next topic is **how Spring actually stores cache data internally (ConcurrentHashMap vs Redis vs Caffeine vs Hazelcast)**, which is where most interviewers start asking architecture-level questions.