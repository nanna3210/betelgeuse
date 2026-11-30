---
notion_page_id: 3f5db6aa-17a8-814d-bfff-c1588daf4631
---
# TTL (Time To Live)

This is one of the most important concepts in caching.

A beginner often thinks:

```text
Cache once
Use forever
```

But that's dangerous.

Because data changes.

---

# The Problem

Suppose customer details are cached.

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return repository.findById(id).get();
}
```

---

First request:

```java
getCustomer(101L);
```

Database returns:

```text
Name : Nanna
City : Bhubaneswar
```

Spring caches it.

```text
customers
    └── 101 -> Customer
```

---

Now suppose after 2 days:

```text
Customer changes address
```

Database:

```text
Name : Nanna
City : Bangalore
```

---

But cache still contains:

```text
Name : Nanna
City : Bhubaneswar
```

Cache has become stale.

---

# Solution: TTL

TTL means:

```text
Time To Live
```

It defines:

> How long an item can stay in cache before it expires.

---

# Example

Suppose TTL:

```text
10 Minutes
```

Timeline:

```text
10:00 AM
Customer Cached
```

Cache:

```text
101 -> Customer
```

---

At:

```text
10:05 AM
```

Still valid.

```text
Cache Hit
```

---

At:

```text
10:09 AM
```

Still valid.

```text
Cache Hit
```

---

At:

```text
10:10 AM
```

TTL expired.

Redis removes entry.

```text
(no entry)
```

---

Next request:

```java
getCustomer(101L);
```

Flow:

```text
Cache Miss
      ↓
Database Hit
      ↓
Fresh Data Loaded
      ↓
Stored Again
```

---

# Visual Timeline

```text
10:00   Cache Created
  |
  |
  |
10:10   Cache Expired
```

Think of cache like milk.

```text
Milk has expiry date

Cache has TTL
```

After expiry:

```text
Throw it away
```

---

# Why TTL Is Important

Without TTL:

```text
Customer cached today
```

Still cached:

```text
Tomorrow
Next Week
Next Month
```

Possibly incorrect.

---

With TTL:

```text
Customer cached
      ↓
TTL expires
      ↓
Reload fresh data
```

Much safer.

---

# Banking Examples

### Customer Profile

Changes occasionally.

TTL:

```text
30 Minutes
```

---

### Branch Details

Rarely change.

TTL:

```text
24 Hours
```

---

### Currency Exchange Rates

Change frequently.

TTL:

```text
5 Minutes
```

---

### OTP

Highly sensitive.

TTL:

```text
5 Minutes
```

After 5 minutes:

```text
Automatically deleted
```

---

### Interest Rates

May change daily.

TTL:

```text
1 Hour
```

or

```text
24 Hours
```

depending on business requirements.

---

# Redis Example

Suppose:

```text
customers::101
```

stored with:

```text
TTL = 600 seconds
```

(10 minutes)

Redis stores:

```text
customers::101
        |
        +---- expires at 10:10 AM
```

---

At 10:11 AM:

```text
Entry Gone
```

Redis automatically removes it.

No manual code needed.

---

# Important Understanding

TTL applies to:

```text
Cache Entry
```

not

```text
Database Record
```

Many beginners confuse this.

---

Database:

```text
Customer 101
```

still exists.

Only cache entry expires.

```text
customers::101
```

removed.

---

# What Happens After Expiry?

Let's trace it.

---

Cache:

```text
customers::101
```

expires.

---

User requests:

```java
getCustomer(101L);
```

Spring:

```text
Check Cache
```

Result:

```text
Not Found
```

---

Then:

```text
Database Query
```

returns latest data.

---

Then:

```text
Store Again In Cache
```

with a fresh TTL.

---

This process is called:

```text
Cache Refresh Through Re-population
```

---

# Real Production Flow

```text
Request
   |
   v
Redis
   |
   |
   +---- Found ?
            |
     Yes ----------> Return Data
            |
            No
            |
            v
       Database
            |
            v
       Store In Redis
            |
            v
       Return Data
```

This is happening millions of times every day in banking, e-commerce, and payment systems.

---

# Can Spring Set TTL?

Many developers try:

```java
@Cacheable(
    value = "customers",
    ttl = "10m"
)
```

❌ Invalid.

Spring Cache abstraction has no TTL attribute.

Why?

Because TTL depends on the cache provider.

---

Example:

### Redis

Supports TTL.

### Caffeine

Supports TTL.

### Hazelcast

Supports TTL.

### ConcurrentHashMap

No native TTL.

---

So TTL is configured in the cache provider, not in `@Cacheable`.

---

# Redis Example Conceptually

```yaml
spring:
  cache:
    type: redis
```

Then Redis configuration may define:

```text
Customer Cache
TTL = 10 minutes
```

Now every customer entry automatically expires after 10 minutes.

---

# Banking Use Case

Suppose:

```java
@Cacheable("loanEligibility")
public LoanResult checkEligibility(Long customerId)
```

You cannot cache forever.

Why?

Because:

```text
Salary changes
Credit score changes
Existing loans change
```

Eligibility changes.

A TTL such as:

```text
15 Minutes
```

may be appropriate.

---

# Common Interview Question

### Question

What happens when TTL expires?

### Answer

When TTL expires, the cache entry is removed automatically by the cache provider. The next request results in a cache miss, causing the application to fetch fresh data from the database and repopulate the cache.

---

# Another Interview Question

### Question

Can TTL be configured using `@Cacheable`?

### Answer

No. `@Cacheable` only defines caching behavior. TTL is configured in the underlying cache provider such as Redis, Caffeine, Hazelcast, or EhCache.

---

# One More Important Concept

TTL solves:

```text
Stale Data Problem
```

But introduces:

```text
Cache Misses After Expiry
```

So choosing TTL is a balance:

|TTL|Result|
|---|---|
|Very Small|Fresh data but more DB calls|
|Very Large|Fewer DB calls but stale data risk|
|Proper TTL|Good balance|

Choosing the right TTL is a business decision, not just a technical one.

---

TTL vs `@CachePut`
Absolutely. Here's a consolidated interview-quality document that combines both discussions into a single set of notes you can save.

# Cache TTL vs `@CachePut` — Why Both Are Needed

## Introduction

Many developers wonder:

> **"If I am using `@CachePut`, why do I need a TTL (Time-To-Live) on my cache?"**

The answer is that **`@CachePut` and TTL solve different problems.** They complement each other rather than replace one another.

---

# What is `@CachePut`?

`@CachePut` updates the cache whenever the annotated method is executed.

```java
@CachePut(value = "products", key = "#product.id")
public Product updateProduct(Product product) {
    return repository.save(product);
}
```

### Flow

```
Client
   │
   ▼
Update Product API
   │
   ▼
Update Database
   │
   ▼
Update Cache
```

After execution

```
Database

Product 101 → ₹150

Cache

Product 101 → ₹150
```

Both database and cache remain synchronized.

---

# Limitation of `@CachePut`

`@CachePut` executes **only if the application calls that method**.

If the method is never executed,

```
No Cache Update
```

This creates situations where the cache becomes stale.

---

# Example 1 – Database Updated Outside Your Application

Suppose another system updates the database.

Examples include:

- Another Microservice
    
- SQL Script
    
- Batch Job
    
- Kafka Consumer
    
- ETL Process
    
- Stored Procedure
    
- Admin Portal
    

```
Database

Product 101 → ₹200
```

Cache still contains

```
Product 101 → ₹150
```

Since your application's `updateProduct()` method was never called,

```
@CachePut never executes.
```

Users continue receiving outdated data.

---

# How TTL Solves This

Assume TTL = **10 minutes**

```
10:00

Cache
101 → ₹150

Database
101 → ₹150
```

At **10:05**

Another application updates the database.

```
Database
101 → ₹200

Cache
101 → ₹150
```

At **10:10**

TTL expires.

```
Cache Entry Deleted
```

Next request

```
GET /products/101
```

```
Cache Miss
       │
       ▼
Read Database
       │
       ▼
Cache Updated
```

Now

```
Cache

101 → ₹200
```

The stale data disappears automatically.

---

# Example 2 – Read-Only Applications

Some applications never update data.

Examples:

- Weather Service
    
- Currency Exchange Rates
    
- Cricket Scores
    
- Stock Prices
    
- News Headlines
    

These applications only read data.

There is no method that executes

```java
@CachePut
```

So how does the cache refresh?

Answer:

```
TTL
```

After expiration

```
Cache expires
      │
      ▼
Fresh API Call
      │
      ▼
New Cache Entry
```

---

# Example 3 – Employee Management System

Suppose employee data is managed in an HR application.

Your service only reads employee information.

```
Your Application

       │
       ▼

Redis Cache

       │
       ▼

HR Database
```

When HR updates employee information,

your application never executes

```java
@CachePut
```

Therefore

```
TTL is required
```

to eventually remove stale data.

---

# Example 4 – Application Crash

Suppose

```
Update Database
```

succeeds,

but

```
Application crashes
```

before cache update.

Result

```
Database

Salary = 90000

Cache

Salary = 80000
```

Without TTL

```
Wrong value remains forever.
```

With TTL

```
Cache automatically expires.

Fresh value is loaded from the database.
```

TTL acts as a safety net.

---

# OTP – The Best Real-World Example of TTL

OTP is probably the easiest example to understand TTL.

When a user requests an OTP,

```
Generate OTP
      │
      ▼
Store in Redis
```

```
Key

OTP:user123

Value

483921

TTL

5 Minutes
```

Redis

```
OTP:user123

483921

Expires in 5 minutes
```

---

## User Verifies OTP

Application

```java
String otp = redisTemplate.opsForValue().get("OTP:user123");
```

If OTP matches

```
Login Successful
```

Usually

```java
redisTemplate.delete("OTP:user123");
```

removes it immediately.

---

## User Never Uses OTP

Suppose the user closes the browser.

Without TTL

```
OTP:user123

483921
```

remains forever.

Imagine

```
10 Million OTPs generated daily

20%

never used
```

That leaves

```
2 Million expired OTPs every day
```

After one month

```
60 Million useless OTPs
```

wasting Redis memory.

---

## TTL Solves It

Store OTP with

```
TTL = 5 Minutes
```

After five minutes

```
Redis automatically deletes the key.
```

No scheduler.

No cleanup job.

No manual deletion.

Everything happens automatically.

---

# Why `@CachePut` Cannot Replace TTL

Suppose

```java
@CachePut("otp")
public String generateOtp(String userId) {
    return createOtp();
}
```

This only stores the OTP.

It does **not** remove it after five minutes.

`@CachePut` simply means

> "Whenever this method executes, update the cache."

It does **not** mean

> "Automatically delete this entry after a specified duration."

That is exactly what TTL is designed for.

---

# Redis Example

Store OTP with expiration

```java
redisTemplate.opsForValue()
             .set("OTP:user123", otp, Duration.ofMinutes(5));
```

Equivalent Redis command

```
SET OTP:user123 483921 EX 300
```

After 300 seconds

```
Redis deletes the key automatically.
```

---

# Other Common TTL Use Cases

|Use Case|Typical TTL|
|---|---|
|OTP|2–10 minutes|
|Password Reset Token|15–30 minutes|
|Email Verification Token|24 hours|
|Login Session|30 minutes or more|
|Rate Limiter Counters|1 minute|
|Temporary Shopping Cart|30 minutes|
|Distributed Lock|Few seconds/minutes|
|API Response Cache|Few minutes|
|Weather Data|5–10 minutes|
|Currency Exchange Rates|15–60 minutes|

---

# `@CachePut` vs TTL

|Feature|`@CachePut`|TTL|
|---|---|---|
|Updates cache after method execution|✅|❌|
|Automatically expires entries|❌|✅|
|Prevents stale data forever|❌|✅|
|Works if DB updated by another service|❌|✅|
|Cleans up unused cache entries|❌|✅|
|Useful for write operations|✅|❌|
|Useful for temporary data|❌|✅|
|Acts as a safety net|❌|✅|

---

# When Should You Use Each?

### Use `@CachePut`

- Data updated through your application
    
- Keep cache immediately synchronized
    
- Write operations
    
- CRUD APIs
    

Examples

- Update Customer
    
- Update Product
    
- Update Employee
    

---

### Use TTL

- Temporary data
    
- OTP
    
- Sessions
    
- Tokens
    
- Frequently changing data
    
- Read-only caches
    
- Data updated by external systems
    
- Automatic cleanup of stale entries
    

---

# Enterprise Best Practice

Large-scale systems rarely rely on only one mechanism.

They combine:

```
Application Update
        │
        ▼
Database Updated
        │
        ▼
@CachePut updates cache immediately
        │
        ▼
TTL eventually expires entries
        │
        ▼
Fresh data loaded automatically when required
```

This provides:

- Immediate consistency after known updates.
    
- Automatic cleanup of stale or unused entries.
    
- Protection against external database updates.
    
- Recovery from application failures or missed cache updates.
    
- Efficient memory management.
    

---

# Interview Answer (Best Answer)

> **`@CachePut` and TTL serve different purposes and are often used together. `@CachePut` updates the cache immediately after a method executes, ensuring consistency when the application itself modifies the data. However, it only works if that specific method is invoked. If data changes outside the application—such as through another microservice, a batch job, direct database updates, or if a cache update fails—the cached value can become stale. TTL (Time-To-Live) acts as a safety net by automatically expiring cache entries after a configured duration, ensuring stale data is eventually removed. TTL is also essential for temporary data like OTPs, sessions, password reset tokens, and rate-limiting counters, where entries should disappear automatically even if they are never accessed again. In enterprise applications, the recommended approach is to use `@CachePut` (or `@CacheEvict`) for immediate cache consistency after writes, and TTL to guarantee eventual freshness and automatic cleanup.**

---

## One-line Summary to Remember

> **`@CachePut` keeps the cache consistent when your application writes data, whereas TTL guarantees that stale or temporary data never lives forever. Enterprise applications use both together for correctness, resilience, and efficient memory management.**