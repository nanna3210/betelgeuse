---
notion_page_id: 3f5db6aa-17a8-8127-9cdf-f392bfac551f
---
Now we move to the **write side of caching**.

Until now we only discussed:

```text
Read Request
      |
      v
Cache
      |
      v
Database
```

But what happens when data is **created or updated**?

That's where:

```text
Write Through
Write Around
Write Back (Write Behind)
```

come in.

---

# The Problem

Suppose customer profile is cached.

```text
Cache
-----
101 -> Nanna
```

Database:

```text
Customer Table
--------------
101 -> Nanna
```

---

User updates profile:

```text
Nanna
   ↓
Nanna Dash
```

Question:

```text
Which should be updated first?

Cache?
Database?
Both?
```

Different strategies answer this differently.

---

# 1. Write Through Cache

In Write Through:

```text
Application
      |
      v
    Cache
      |
      v
   Database
```

Application writes only to cache.

Cache automatically writes to database.

---

# Flow

User updates:

```text
Nanna Dash
```

---

Application:

```text
Write To Cache
```

---

Cache:

```text
Update Cache
      |
      v
Update Database
```

---

Only after both succeed:

```text
Success
```

returned.

---

# Visualization

```text
Application
      |
      v
    Cache
      |
      v
 Database
```

Every write passes through cache.

That's why it's called:

```text
Write Through
```

---

# Banking Example

Update customer address.

```text
New Address
```

Flow:

```text
Application
      |
      v
Cache Updated
      |
      v
Database Updated
      |
      v
Success
```

Now:

```text
Cache = Fresh
Database = Fresh
```

Always consistent.

---

# Advantage

Consistency.

```text
Cache == Database
```

almost all the time.

---

# Disadvantage

Every write must update:

```text
Cache
+
Database
```

which increases write latency.

---

# Example

Without cache:

```text
Update DB
20 ms
```

---

Write Through:

```text
Update Cache
+
Update DB

40 ms
```

---

# 2. Write Around Cache

This is very common.

Instead of writing through cache:

```text
Application
      |
      v
   Database
```

directly.

Cache is ignored.

---

Flow

Update:

```text
Customer Updated
```

---

Application:

```text
Update Database
```

Only.

---

Cache:

```text
Untouched
```

---

Usually cache entry is evicted.

```text
Remove Cached Customer
```

---

Visualization

```text
Application
      |
      v
 Database

Cache Bypassed
```

---

# Banking Example

Customer changes phone number.

```text
Database Updated
```

Then:

```text
Cache Removed
```

using:

```java
@CacheEvict
```

---

Next read:

```text
Cache Miss
      |
      v
Database
      |
      v
Fresh Data Cached
```

---

This is actually what many Spring applications do.

---

# Real Spring Example

```java
@CacheEvict(
    value="customers",
    key="#customer.id"
)
public void updateCustomer(Customer customer){
    repository.save(customer);
}
```

Flow:

```text
Update DB
      |
      v
Remove Cache
```

---

Next request:

```text
Cache Miss
      |
      v
Database
      |
      v
Fresh Cache Entry
```

---

# Advantage

Writes are fast.

Only database update.

---

# Disadvantage

Next read becomes cache miss.

---

# 3. Write Back (Write Behind)

This is the most interesting.

---

Application writes:

```text
Customer Update
```

---

Cache updates immediately.

```text
Cache Updated
```

---

Application gets success instantly.

---

Database update happens later.

```text
Cache
  |
  |
  v
Async Database Update
```

---

Visualization

```text
Application
      |
      v
    Cache
      |
      |
      +---- Immediate Success
      |
      v
Async Database Write
```

---

# Example

User changes address.

---

Immediately:

```text
Cache Updated
```

---

Application receives:

```text
Success
```

within milliseconds.

---

A background process later updates database.

---

# Why Use It?

Speed.

---

Normal write:

```text
Cache
+
Database
```

might take:

```text
40 ms
```

---

Write Back:

```text
Cache Only
```

might take:

```text
2 ms
```

---

Very fast.

---

# Real Example

Imagine:

```text
Stock Market Trades
Gaming Scores
Analytics Counters
View Counts
```

Millions of updates per second.

Updating database every time is expensive.

---

Instead:

```text
Update Cache
```

immediately.

Database receives batched updates later.

---

# Banking Problem

Suppose:

```text
Account Balance
```

updated using Write Back.

---

Cache:

```text
₹10000
```

updated to:

```text
₹9000
```

---

Before DB update happens:

```text
Cache Server Crashes
```

---

Database still has:

```text
₹10000
```

---

Money lost.

Bad day 😄

---

This is why banks usually avoid pure Write Back for critical financial transactions.

---

# Comparison

|Feature|Write Through|Write Around|Write Back|
|---|---|---|---|
|Update Cache|Yes|No|Yes|
|Update DB|Immediately|Immediately|Later|
|Consistency|High|High|Lower|
|Write Speed|Medium|Fast|Very Fast|
|Data Loss Risk|Low|Low|Higher|
|Banking Transactions|Common|Very Common|Rare|

---

# Where Does Spring Fit?

Spring Cache:

```java
@Cacheable
@CachePut
@CacheEvict
```

mainly supports:

```text
Cache Aside
+
Write Around
```

patterns.

---

Example:

```java
@CachePut
```

resembles:

```text
Write Through
```

because:

```text
Update DB
Update Cache
```

happen together.

---

Example:

```java
@CacheEvict
```

resembles:

```text
Write Around
```

because:

```text
Update DB
Remove Cache
```

and next read rebuilds cache.

---

# Real Enterprise Banking Pattern

Read:

```java
@Cacheable
```

Flow:

```text
Cache Aside
```

---

Update:

```java
@CacheEvict
```

Flow:

```text
Write Around
```

---

Why?

Because:

```text
Simple
Reliable
Easy To Maintain
```

---

# Interview Question

### Difference between Write Through and Write Back?

**Write Through** updates cache and database synchronously before returning success. It provides strong consistency but slower writes.

**Write Back** updates cache immediately and returns success, while database updates happen asynchronously later. It provides faster writes but carries a risk of data loss if the cache fails before persisting changes.

---

# Complete Caching Journey So Far

```text
@EnableCaching
       |
       v
@Cacheable
       |
       v
Cache Aside
       |
       v
TTL
       |
       v
Cache Stampede
       |
       v
@CachePut
       |
       v
@CacheEvict
       |
       v
Read Through
       |
       v
Write Through
Write Around
Write Back
```

The next major topic is **Cache Penetration, Cache Avalanche, and Cache Breakdown** — three interview terms that are frequently asked together and are often confused even by experienced developers.