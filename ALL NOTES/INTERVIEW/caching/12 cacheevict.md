---
notion_page_id: 3f5db6aa-17a8-8187-81c8-c5b02e17be39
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

---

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