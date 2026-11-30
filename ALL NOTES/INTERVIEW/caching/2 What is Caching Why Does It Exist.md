# Module 1: What is Caching? Why Does It Exist?

Before learning Spring Boot annotations like `@Cacheable`, you must understand **why caching was invented**.

Most developers learn:

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return customerRepository.findById(id).get();
}
```

But they don't understand the problem it solves.

---

# Real Banking Scenario

Suppose ABC Bank has 10 million customers.

A customer logs in to mobile banking.

The dashboard needs:

- Customer Profile
    
- Account Details
    
- Branch Details
    
- Loan Details
    

Every request hits the database.

```mermaid
flowchart TD

A[Mobile App] --> B[Customer Service]
B --> C[(Database)]

A2[Mobile App] --> B
B --> C

A3[Mobile App] --> B
B --> C
```

Now imagine:

- 1 million customers online
    
- Same customer profile requested repeatedly
    

Example:

```text
Customer ID = 1001
```

Requested:

- Dashboard
    
- Profile Page
    
- Loan Page
    
- Credit Card Page
    

All asking for the same data.

Without cache:

```text
DB Query #1
DB Query #2
DB Query #3
DB Query #4
```

Database keeps doing the same work again and again.



- ABC Bank has 10 million customers.
- A customer logs in to mobile banking.
- Multiple pages request the same customer's profile.
- Without caching, repeated requests may execute repeated database queries.
- With caching, the application can reuse previously retrieved data instead of querying the database every time.
![pasted image 20261010015127.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010015127.png)

Without a cache, the application might query the database four times for the same profile. With a cache, it might query the database once and serve the other requests from the cache.

Important: This assumes each page requests the same data, the cache entry is still valid, and the requests can share the same cache entry.

## 2. How caching changes the architecture

Mobile App / API Request
![pasted image 20261010015312.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010015312.png)




> Every request hits the database.

That's true for the described implementation if there is no caching and every request requires a database lookup. However, it is not universally true: an application could already use caching, database connection pooling, or other optimizations.

Also, opening four pages does not automatically mean four identical queries. Each page may need different information.

|Requested data|Same cache entry?|
|---|---|
|Customer name and contact details|Possibly|
|Account balance|Usually a separate entry with stricter freshness requirements|
|Branch details|Often shared by many customers|
|Loan status|Separate data with its own invalidation requirements|
|Credit card transactions|Separate, potentially sensitive and frequently changing|

A good cache key identifies both the data and the relevant customer or entity. For example, `customer:1001:profile` is preferable to a generic key such as `profile`.

## 4. Does 10 million customers mean 10 million cache entries?

Not necessarily.

The bank may have 10 million registered customers but only a fraction online simultaneously. Even among active customers, only some profile records may be requested frequently.

Caching every customer's entire profile could waste memory. A production system normally uses a bounded cache, expiration policies, and eviction.
![pasted image 20261010015653.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010015653.png)

- Caffeine (L1): Very fast, local to one application instance.
- Redis (L2): Shared among application instances.
- Database: The durable source of truth.
If the profile isn't in Caffeine, the service checks Redis. If it isn't in Redis either, the service queries the database and may populate both caches.

## 5. The banking-specific caution

Caching is not equally suitable for all banking data.

- Customer profile: Often a good candidate, provided updates invalidate or refresh the cache.
- Branch information: Often an excellent candidate because it changes infrequently.
- Account balance: Requires careful freshness and consistency controls.
- Money transfers and payments: Must not rely on a potentially stale cache to authorize or execute financial transactions.

For example, if a customer's balance changes from ₹10,000 to ₹7,000 after a payment, a stale cache must not cause the application to treat ₹10,000 as the authoritative balance for a financial decision.



# What is a Cache?

A cache is simply:

> A temporary fast storage that keeps frequently used data closer to the application.

Think:

```text
Database = Big warehouse

Cache = Nearby shelf
```

Instead of walking to the warehouse every time:

```text
Shelf -> Instant
Warehouse -> Slow
```

---

# Real Life Example
Imagine your kitchen.
Without cache:
```text
Need Sugar
↓
Go to market
↓
Come back
```
Every time.
With cache:
```text
Need Sugar
↓
Kitchen Jar
↓
Done
```
Kitchen jar = Cache
Market = Database

---

# Latency Comparison

Approximate timings:

|Storage|Time|
|---|---|
|CPU Cache|Nanoseconds|
|RAM|Microseconds|
|Redis Cache|Sub-milliseconds|
|Database Query|Milliseconds|
|Remote Database|Tens/Hundreds of ms|

Example:

```text
Redis = 1 ms

Database = 50 ms
```

100 requests:

```text
Redis
100 × 1 ms
= 100 ms

Database
100 × 50 ms
= 5000 ms
```

Huge difference.

---
should add Caffeine L1 cache, Hibernate L1 cache (Persistence Context), Hibernate L2 cache, and application-level Redis L2 cache as separate entries.

The important distinction is that these caches don't all operate at the same level. Some store Java objects inside a JVM, some store database entities, and others are separate network services.

## 1. Cache and storage hierarchy for Java/Spring Boot

The following are approximate orders of magnitude, not guaranteed timings. Actual performance depends on hardware, data size, network latency, database indexes, load, and cache configuration.

|Storage / cache|Where it lives|Typical access latency|
|---|---|---|
|CPU L1 cache|Inside CPU core|~0.5–1 ns|
|CPU L2 cache|Inside CPU core|~2–10 ns|
|CPU L3 cache|Shared CPU cache|~10–30 ns|
|Java primitive / local variable access|JVM execution|Usually ns-scale, highly context-dependent|
|Hibernate L1 cache (Persistence Context)|Java objects in one persistence context|Usually ns to sub-µs for lookup; varies|
|Caffeine L1 cache|JVM heap, in-process|Usually tens to hundreds of ns for a simple hit; sometimes longer|
|RAM access|Main memory|Roughly tens to 100+ ns for a memory access|
|Hibernate L2 cache|In-process or external provider, depending on configuration|Provider-dependent; often ns–µs locally or µs+ remotely|
|Redis cache|Separate server or cluster, accessed over a network|Often sub-ms to a few ms|
|Local database query|Database on same host/network|Often ~0.1–10+ ms|
|Remote database query|Network plus database processing|Often several ms to tens or hundreds of ms|

Notice that Caffeine and Hibernate L1 cache are not the same cache, even though both may store objects in JVM memory.

## 2. The complete listing you should keep in your notes

|#|Cache / storage|Scope|What it caches|
|---|---|---|---|
|1|CPU L1 / L2 / L3|CPU hardware|Recently used memory data and instructions|
|2|Hibernate L1 cache|One Hibernate `Session` / JPA `EntityManager`|Managed entity objects|
|3|Caffeine L1 cache|One application JVM|Application-defined objects, DTOs, query results|
|4|Hibernate L2 cache|Across persistence contexts|Configured entity, collection, and possibly query-related data|
|5|Redis application cache|Shared across application instances|Profiles, reference data, API responses, etc.|
|6|Operating system page cache|Operating system|Recently accessed file contents|
|7|Database buffer pool|Database engine|Database pages and index pages in memory|
|8|Database query cache, if supported/configured|Database engine|Depends on the database; for example, MySQL's old query cache was removed in MySQL 8.0|
|9|Database storage|Persistent storage|Durable tables and indexes|

Important: Hibernate L2 cache and Redis are not necessarily two consecutive layers. Hibernate L2 can itself use a provider backed by a remote cache, and an application can separately use Redis through Spring Cache. The architecture determines whether they are chained or independent.

## 3. Specifically: Hibernate L1 vs Caffeine L1

## Hibernate L1 — Persistence Context

Automatic ORM behavior

- Associated with a particular `EntityManager` or Hibernate `Session`.
    
- Keeps track of managed entities and their identity.
    
- Within the same persistence context, loading the same entity by ID normally reuses the managed object instead of issuing another SELECT.
    
- Cleared when the persistence context ends, or explicitly cleared/evicted.
    

## Caffeine L1 — Application cache

Explicitly configured
- Lives in the JVM heap of an application instance.
- Can cache DTOs, profiles, reference data, and other computed results.
- Can be shared by multiple requests handled by that same application instance.
- Uses configured expiration and eviction policies, such as `expireAfterWrite` and `maximumSize`.
    

### Example: Hibernate L1

```java
@Transactional(readOnly = true)
public void example(Long customerId) {
    Customer first = entityManager.find(Customer.class, customerId);
    Customer second = entityManager.find(Customer.class, customerId);

    System.out.println(first == second); // Normally true
}
```

Within the same persistence context, the second lookup normally returns the same managed entity instance. If the entity is already managed, Hibernate usually does not need another database query.

But if a new HTTP request starts a new transaction with a new persistence context, Hibernate L1 generally cannot reuse the previous request's persistence context.

### Example: Caffeine L1

```java
@Service
public class CustomerService {

    @Cacheable(
        cacheNames = "customerProfiles",
        key = "#customerId"
    )
    public CustomerProfile getProfile(Long customerId) {
        return repository.fetchProfile(customerId);
    }
}
```

With Spring Cache configured to use Caffeine, subsequent calls with the same key can return the cached profile without invoking the method body, while the entry remains valid.

Unlike Hibernate L1, this cache can survive the end of a transaction and be reused by later requests handled by the same JVM.

## 4. How they fit into your banking scenario

![pasted image 20261010021147.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010021147.png)
Conceptual application-cache path. Hibernate L1 is used when ORM entity operations occur; it is not automatically the next step after Redis.

When Hibernate retrieves an entity, it can use its own L1 persistence context and, if enabled, Hibernate L2. However, an application-level Caffeine or Redis cache may return a DTO before Hibernate is involved at all.

## 5. Three things to remember for interviews

1. Hibernate L1 is scoped to a persistence context. It is not a shared application-wide cache.
    
2. Caffeine L1 is scoped to a JVM instance. Multiple application instances have separate Caffeine caches, so invalidation and freshness need consideration.
    
3. Redis is usually a remote shared cache. It adds network overhead but can share cached data across multiple application instances.
    

One final correction to your latency slide: RAM access is often on the order of tens to 100+ nanoseconds, while Caffeine lookups can be very fast but depend on hashing, contention, and object operations. Redis usually takes microseconds to milliseconds depending on network and load. Don't present these as strict performance guarantees.
# How Cache Works

Suppose customer profile is requested.

## First Request

```text
Customer ID = 1001
```

Cache is empty.

```mermaid
flowchart LR

A[Request] --> B{Cache?}
B -->|Miss| C[(Database)]
C --> D[Store in Cache]
D --> E[Return Data]
```

This is called:

## Cache Miss

Meaning:

```text
Data not found in cache
```

---

## Second Request

Same customer.

```text
Customer ID = 1001
```

Now cache contains data.

```mermaid
flowchart LR

A[Request] --> B{Cache?}
B -->|Hit| C[Return Cached Data]
```

This is called:

## Cache Hit

Meaning:

```text
Data found in cache
```

No database query.

---

# Cache Hit Ratio

Interviewers love this.

Formula:

Example:

```text
Hits = 900

Misses = 100
```

Result:

```text
90%
```

Meaning:

90% of requests avoided the database.

---

# Why Not Put Everything In Cache?

Important interview question.

Many beginners think:

```text
Cache everything.
```

Wrong.
Because cache has:
- Limited memory
- Stale data problems
- Synchronization issues
- Extra infrastructure cost
    

---

# Banking Example

Consider:
### Customer Name
```text
Nanna Dash
```
Changes rarely.
Good candidate for cache.
---
### Branch Details

```text
IFSC
Branch Name
Address
```

Changes rarely.

Good candidate.

---

### Currency Exchange Rates

Updated every few minutes.

Can be cached with TTL.

Good candidate.

---

### Account Balance

```text
₹10,000
```

User transfers:

```text
₹8,000
```

Actual balance:

```text
₹2,000
```

Cache still shows:

```text
₹10,000
```

Dangerous.

Usually not cached directly in banking systems.

---

### OTP

Never cache.

Very short-lived and security-sensitive.

---

# Benefits of Caching

## 1. Faster Response

Without Cache:

```text
50 ms
```

With Cache:

```text
1 ms
```

---

## 2. Reduced Database Load

Without cache:

```text
1 Million Requests
=
1 Million Queries
```

With cache:

```text
1 Million Requests
=
50,000 Queries
```

---

## 3. Better Scalability

More users.

Same database.

Still works.

---

## 4. Lower Cost

Fewer database servers.

Less CPU.

Less IO.

---

# Problems Introduced By Cache

Caching is not free.

It creates new problems.

## Problem 1: Stale Data

Database:

```text
Address = Mumbai
```

Cache:

```text
Address = Mumbai
```

Customer updates:

```text
Address = Delhi
```

Database updated.

Cache not updated.

Now:

```text
Database = Delhi

Cache = Mumbai
```

Wrong data.

---

## Problem 2: Memory Usage

Cache consumes RAM.

RAM is expensive.

---

## Problem 3: Consistency

Keeping cache and database synchronized is hard.

This is the biggest challenge in enterprise systems.

---

# Industry Rule

A famous saying:

> There are only two hard things in Computer Science:
> 
> 1. Cache invalidation
>     
> 2. Naming things
>     

Interviewers often quote this.

---

# Banking Architecture Example

```mermaid
flowchart LR

A[Mobile Banking App]
--> B[Customer Service]

B --> C[(Redis Cache)]

C -->|Miss| D[(MySQL)]

D --> C
```

Flow:

1. Check Redis
    
2. If found → return
    
3. If not found → query DB
    
4. Save in Redis
    
5. Return response
    

This pattern is called **Cache Aside**, which we'll learn next.

---

# Interview-Ready Answer

### What is Caching?

> Caching is a technique of storing frequently accessed data in a fast storage layer so that future requests can be served faster without repeatedly accessing the primary data source such as a database. It improves performance, reduces database load, decreases latency, and increases scalability. However, it introduces challenges such as stale data, cache consistency, and cache invalidation.

---

# Common & Tricky Interview Questions

### Q1: What is Cache Hit?

Data found in cache.

No database access needed.

---

### Q2: What is Cache Miss?

Data not found in cache.

Application must fetch from database.

---

### Q3: Why is caching used?

- Faster response
    
- Less DB load
    
- Better scalability
    
- Reduced cost
    

---

### Q4: What is the biggest challenge in caching?

Cache consistency / cache invalidation.

---

### Q5: Is caching always beneficial?

No.

Caching wrong data can create stale-data issues and increase complexity.

---

## Homework (Important)

For each of these banking entities, tell me whether you would cache it and **why**:

1. Customer Profile
    
2. Customer Address
    
3. Account Balance
    
4. Transaction History
    
5. Bank Branch Details
    
6. Currency Exchange Rates
    
7. OTP
    
8. Loan Interest Rates
    

After your answers, we'll move to **Module 2: What Should Be Cached and What Should Never Be Cached?** where we'll think like a senior engineer rather than just a Spring Boot developer.
# synchronisation issue

Synchronization issues mean keeping cached data consistent when multiple application instances or threads read and update the same data concurrently.

Let's understand this using your banking example with Spring Boot, Caffeine, and Redis.

## 1. Example: Two users update the same customer data

Suppose a customer has this profile:

```
Customer ID: 1001
Phone: 9876543210
```

Your banking application has two instances, each with its own Caffeine L1 cache.
![pasted image 20261010021851.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010021851.png)

Now the customer changes their phone number to `9123456780` through Instance A.

The database is updated, and Instance A updates or invalidates its cache.

But what happens to Instance B?

If Instance B's cache is not updated or invalidated, it might still return the old phone number.
![pasted image 20261010021938.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010021938.png)

This is a cache consistency problem. Synchronization mechanisms help propagate updates or invalidate stale entries.

## 2. What if two threads update the same cached value?

Consider an account balance of ₹10,000.

Two requests execute concurrently:

- Thread A deposits ₹1,000.
    
- Thread B withdraws ₹500.
    

Both threads read ₹10,000 before either writes its result.

![pasted image 20261010022024.png](.assets/obsidian-1796022676920/INTERVIEW-Pasted-image-20261010022024.png)

## Incorrect final result possible

Whichever write happens last may overwrite the other result.

This is a lost-update race if the operations are implemented as unprotected read-modify-write steps.

The correct balance should be ₹10,500.

This is a concurrent update problem. A thread-safe cache protects its internal data structures, but that alone does not make a multi-step business operation atomic.

For actual banking transactions, use database transactions and appropriate concurrency controls, such as atomic SQL updates, optimistic locking, or pessimistic locking. Do not rely on a cache lock to guarantee financial correctness.

## 3. What synchronization mechanisms can solve these problems?

|Mechanism|Purpose|
|---|---|
|Thread-safe cache|Protects the cache's internal data structures|
|Lock / mutex|Coordinates concurrent operations within its scope|
|Database transaction|Groups database changes into a transaction|
|Optimistic locking (`@Version`)|Detects conflicting entity updates|
|Cache invalidation|Removes stale entries after data changes|
|Redis Pub/Sub or messaging|Can notify instances to invalidate local caches|
|Distributed lock|Coordinates processes when genuinely required; requires careful failure handling|

### Spring Boot example: Cache invalidation

```
@CacheEvict(
    cacheNames = "customerProfiles",
    key = "#customerId"
)
public void updatePhone(Long customerId, String phone) {
    repository.updatePhone(customerId, phone);
}
```

After the method successfully updates the database, Spring evicts the matching cache entry. A subsequent lookup can load the fresh data.

Important: This is a simplified example. The cache eviction must happen after a successful database commit, and evicting one Caffeine cache does not automatically invalidate other instances' local caches. Cross-instance invalidation needs additional coordination, or you can use a shared cache such as Redis.

## 4. The interview takeaway

Synchronization issues arise because cached data can be accessed or modified concurrently by multiple threads or application instances.

There are two key problems:

1. Consistency: Different cache instances can contain different versions of the same data.
    
2. Concurrency: Concurrent operations can race, overwrite each other, or observe inconsistent state.
    

That's why we don't cache everything indiscriminately. We choose appropriate caching policies, invalidation strategies, and consistency guarantees based on the data's importance and how frequently it changes.