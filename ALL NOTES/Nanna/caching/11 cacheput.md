---
notion_page_id: 3f5db6aa-17a8-8180-aab9-d33d29232b95
---
# `@CachePut`

This annotation is often misunderstood because many developers think:
> "`@CachePut` is just another version of `@Cacheable`."
It is not.
The biggest difference is:

|Annotation|Method Executes?|Cache Updated?|
|---|---|---|
|`@Cacheable`|Only on Cache Miss|Yes|
|`@CachePut`|Always|Yes|
|`@CacheEvict`|Usually Yes|Removes Cache|

---

# Real Banking Scenario

Suppose we have:

```java
@Cacheable(value = "customers", key = "#customerId")
public Customer getCustomer(Long customerId) {

    System.out.println("Fetching from DB");

    return repository.findById(customerId).get();
}
```

---

First call:

```java
getCustomer(101L);
```

Output:

```text
Fetching from DB
```

Cache becomes:

```text
customers
    └── 101 -> Customer(name=Nanna)
```

---

Second call:

```java
getCustomer(101L);
```

Output:

```text
(no log)
```

Method never executes.

Data comes directly from cache.

---

# The Problem

Suppose customer updates their profile.

Old data:

```text
Customer
    id = 101
    name = Nanna
```

New data:

```text
Customer
    id = 101
    name = Nanna Dash
```

Database gets updated.

But cache still contains:

```text
101 -> Customer(name=Nanna)
```

Now cache is stale.

---

# Solution: `@CachePut`

```java
@CachePut(
        value = "customers",
        key = "#customer.id"
)
public Customer updateCustomer(Customer customer) {

    System.out.println("Updating DB");

    return repository.save(customer);
}
```

```
#customer.id
```
means:

> "Take the `id` property from the `customer` object." => customer.getId()
---

# What Happens?

Call:

```java
updateCustomer(
    new Customer(
        101L,
        "Nanna Dash"
    )
);
```

Spring does:

```text
Execute Method
      ↓
Update Database
      ↓
Get Returned Customer Object
      ↓
Store Result In Cache
```

Cache becomes:

```text
customers
    └── 101 -> Customer(name=Nanna Dash)
```

---

Notice something important.

Unlike `@Cacheable`:

```text
Cache is NOT checked first.
```

The method executes every single time.

---

# Full Flow

### Existing Cache

```text
customers
    └── 101 -> Customer(name=Nanna)
```

---

User updates profile.

```java
updateCustomer(
        101,
        "Nanna Dash"
);
```

---

Step 1

Method executes.

```text
Updating DB
```

Database:

```text
101 -> Nanna Dash
```

---

Step 2

Method returns:

```java
Customer(
        101,
        "Nanna Dash"
)
```

---

Step 3

Spring updates cache.

```text
customers
    └── 101 -> Customer(name=Nanna Dash)
```

---

Next request:

```java
getCustomer(101L);
```

No DB call.

Fresh data comes directly from cache.

---

# Why Not Use `@Cacheable` Here?

Many beginners think:

```java
@Cacheable(
    value = "customers",
    key = "#customer.id"
)
public Customer updateCustomer(Customer customer)
```

would work.

Let's see.

---

Suppose cache already contains:

```text
101 -> Customer(name=Nanna)
```

Now user updates:

```java
updateCustomer(
    Customer(101,"Nanna Dash")
);
```

Spring first checks cache.

Cache hit.

So:

```text
Method NOT executed
```

Database never updated.

Very dangerous.

This is why update methods should never use `@Cacheable`.

---

# Real Enterprise Pattern

Read API:

```java
@Cacheable(
        value = "customers",
        key = "#customerId"
)
public Customer getCustomer(Long customerId) {
    return repository.findById(customerId).get();
}
```

Update API:

```java
@CachePut(
        value = "customers",
        key = "#customer.id"
)
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```

Flow:

```text
Read
 ↓
Cacheable

Update
 ↓
CachePut

Read Again
 ↓
Gets Fresh Cached Data
```

---

# Visualization

```text
Customer Request
       |
       v
 getCustomer(101)
       |
       v
 Cache Miss
       |
       v
 Database
       |
       v
 Cache Store
```

Later:

```text
updateCustomer(101)
       |
       v
 Database Update
       |
       v
 Cache Update
```

Later:

```text
getCustomer(101)
       |
       v
 Cache Hit
       |
       v
 Fresh Data Returned
```

---

# `@Cacheable` vs `@CachePut`

### `@Cacheable`

```java
@Cacheable("customers")
```

Behavior:

```text
Check Cache
     ↓
Hit ?
 ┌───────┐
 │ Yes   │
 └───────┘
     ↓
Return Cached Data

Method Never Executes
```

---

### `@CachePut`

```java
@CachePut("customers")
```

Behavior:

```text
Execute Method
      ↓
Get Result
      ↓
Update Cache
      ↓
Return Result
```

Method always runs.

---

# Common Banking Use Cases

### `@Cacheable`

```text
Customer Details
Account Details
Branch Details
Loan Rules
Interest Rates
```

Frequently read.

Rarely changed.

---

### `@CachePut`

```text
Update Customer Profile
Update Account Information
Update Branch Details
Update Loan Status
```

Whenever fresh data must immediately replace stale cache.

---

# Interview Answer

**What is the difference between `@Cacheable` and `@CachePut`?**

`@Cacheable` first checks the cache. If data exists, the method is skipped and the cached value is returned. `@CachePut` always executes the method and then updates the cache with the returned result. `@Cacheable` is mainly used for read operations, while `@CachePut` is used for update operations where the cache must stay synchronized with the database.

---

Now we can go to **`@CacheEvict`**, and that's where you'll see exactly why `@CachePut` cannot always replace `@CacheEvict`, which was your earlier question.