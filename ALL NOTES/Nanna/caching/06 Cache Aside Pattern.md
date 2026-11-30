# Module 3: Cache Aside Pattern (The Most Important Caching Pattern)
If you understand **Cache Aside**, you understand about **80% of real-world Spring Boot caching**.
Most companies using:
- Spring Cache
- Redis
- Caffeine
are effectively using Cache Aside.
---
# Banking Scenario
We have:
```java
Customer
{
    id: 101,
    name: "Nanna",
    customerSince: "2020"
}
```
Stored in MySQL.
---
# Without Cache
```java
@Service
@RequiredArgsConstructor
public class CustomerService {
    private final CustomerRepository repository;
    public Customer getCustomer(Long customerId) {
        return repository.findById(customerId)
                .orElseThrow();
    }
}
```
---
## Execution
### Request 1
```java
customerService.getCustomer(101L);
```
DB Hit
### Request 2
```java
customerService.getCustomer(101L);
```
DB Hit
### Request 3
```java
customerService.getCustomer(101L);
```
DB Hit
---
## Problem
```text
Same Customer
Same Query
Same Result
```
Yet:
```text
Request 1 -> DB
Request 2 -> DB
Request 3 -> DB
```
Wasteful.
---
# Cache Aside Concept
Application itself manages cache.
Flow:
```mermaid
flowchart LR
A[Request]
--> B{Cache?}
B -->|Hit| C[Return Data]
B -->|Miss| D[Database]
D --> E[Store In Cache]
E --> C
```
Key point:
> Application decides when to read cache, write cache, and evict cache.
---
# Manual Java Implementation
Forget Spring for a minute.
Let's implement Cache Aside ourselves.
---
## Step 1
Fake Database
```java
@Repository
public class CustomerRepository {
    public Customer findById(Long id) {
        System.out.println("Fetching From Database");
        return new Customer(
                id,
                "Nanna",
                "2020"
        );
    }
}
```
---
## Step 2
Simple Cache
```java
Map<Long, Customer> cache = new HashMap<>();
```
---
## Step 3
Cache Aside Logic
```java
@Service
@RequiredArgsConstructor
public class CustomerService {
    private final CustomerRepository repository;
    private final Map<Long, Customer> cache =
            new HashMap<>();
    public Customer getCustomer(Long customerId) {
        Customer cachedCustomer = cache.get(customerId);
        if(cachedCustomer != null) {
            System.out.println("Cache Hit");
            return cachedCustomer;
        }
        System.out.println("Cache Miss");
        Customer customer =
                repository.findById(customerId);
        cache.put(customerId, customer);
        return customer;
    }
}
```
---
# First Request
```java
customerService.getCustomer(101L);
```
Output
```text
Cache Miss
Fetching From Database
```
Cache becomes:
```java
{
 101 -> Customer(...)
}
```
---
# Second Request
```java
customerService.getCustomer(101L);
```
Output
```text
Cache Hit
```
No DB call.
---
# Third Request
```java
customerService.getCustomer(101L);
```
Output
```text
Cache Hit
```
Again no DB call.
---
# This Is Cache Aside
```text
Read Cache First
       ↓
If Missing
       ↓
Read DB
       ↓
Put In Cache
       ↓
Return Result
```
Memorize this.
Interviewers ask it constantly.
---
# Spring Boot Version
Spring automates everything.
---
## Configuration
```java
@Configuration
@EnableCaching
public class CacheConfig {
}
```
---
## Service
```java
@Service
@RequiredArgsConstructor
public class CustomerService {
    private final CustomerRepository repository;
    @Cacheable(
            value = "customers",
            key = "#customerId"
    )
    public Customer getCustomer(Long customerId) {
        System.out.println("Fetching From DB");
        return repository.findById(customerId)
                .orElseThrow();
    }
}
```
---
# First Request
```java
customerService.getCustomer(101L);
```
Output
```text
Fetching From DB
```
Cache Miss.
---
# Second Request
```java
customerService.getCustomer(101L);
```
Output
```text
(no log)
```
Because Spring returned data from cache.
---
# What Spring Does Internally
Conceptually Spring generates something like:
```java
public Customer getCustomer(Long id) {
    if(cache.containsKey(id)) {
        return cache.get(id);
    }
    Customer customer =
            repository.findById(id);
    cache.put(id, customer);
    return customer;
}
```
You don't write it.
Spring writes it for you.
---
# Banking Example
Customer Dashboard
```http
GET /customers/101
```
---
## First Login
```text
Cache Miss
↓
MySQL
↓
Redis
↓
Response
```
---
## Next 100 Requests
```text
Redis
↓
Response
```
No MySQL.
Huge performance gain.
---
# Updating Customer
Suppose:
```java
Customer
{
  id : 101,
  name : "Nanna"
}
```
Customer changes name.
```java
Customer
{
  id : 101,
  name : "Nanna Dash"
}
```
Now cache becomes stale.
---
# Option 1 - Evict
```java
@CacheEvict(
        value = "customers",
        key = "#customer.id"
)
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
---
Flow
```text
Update DB
↓
Remove Cache
↓
Next Read Loads Fresh Data
```
---
# Option 2 - CachePut
```java
@CachePut(
        value = "customers",
        key = "#customer.id"
)
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
---
Flow
```text
Update DB
↓
Update Cache
↓
Return Updated Data
```
---

%%___________%%

These two are both used when **updating data**, but they handle the cache differently.
## 1. `@CacheEvict`
```java
@CacheEvict(value = "customers", key = "#customer.id")
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
Meaning:
> **After the method executes, remove this customer from the cache.**
Suppose:
```text
Database:
Customer 101 → name = "John"
Redis:
customers::101 → name = "John"
```
You update:
```text
customer.id = 101
customer.name = "Mike"
```
The method saves:
```text
Database → Mike
```
Then `@CacheEvict` removes:
```text
Redis
customers::101 → ❌ deleted
```
Next time someone requests customer 101:
```text
GET customer 101
       ↓
Redis → MISS
       ↓
Database → Mike
       ↓
Redis → store Mike
```
### So `@CacheEvict` means:
```text
UPDATE DB
   ↓
DELETE CACHE
```
---
# 2. `@CachePut`
```java
@CachePut(value = "customers", key = "#customer.id")
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
Meaning:
> **Execute the method normally AND put the returned result into the cache.**
Suppose:
```text
Redis:
customers::101 → John
```
You update the customer:
```text
customer.id = 101
customer.name = Mike
```
The method executes:
```java
Customer updated = repository.save(customer);
```
Suppose it returns:
```text
Customer 101 → Mike
```
Then `@CachePut` does:
```text
Database → Mike
Redis    → Mike
```
So:
```text
UPDATE DB
   ↓
UPDATE CACHE with returned object
```
---
# The biggest difference
|`@CacheEvict`|`@CachePut`|
|---|---|
|Removes cache entry|Updates cache entry|
|Cache becomes empty for that key|Cache contains new value|
|Next read causes cache miss|Next read gets updated value from cache|
|Good when you don't want to manage cached value|Good when returned object is the correct new cached value|
---
## Example side by side
Starting state:
```text
DB:     Customer 101 = John
Redis:  Customer 101 = John
```
### `@CacheEvict`
```text
repository.save()
      ↓
DB = Mike
      ↓
Redis entry deleted
```
Final:
```text
DB:     101 = Mike
Redis:  101 = ❌
```
Next `getCustomer(101)` reloads Mike from DB.
---
### `@CachePut`
```text
repository.save()
      ↓
DB = Mike
      ↓
returned Customer = Mike
      ↓
Redis = Mike
```
Final:
```text
DB:     101 = Mike
Redis:  101 = Mike
```
No cache miss on the next read.
---
# One important point
`@CachePut` **does not skip the method execution**.
This is very important.
With:
```java
@Cacheable
public Customer getCustomer(Long id) {
    return repository.findById(id);
}
```
Spring can do:
```text
Cache HIT
   ↓
Return cached value
   ↓
Method does NOT execute
```
But with:
```java
@CachePut
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
Spring always executes:
```text
updateCustomer()
      ↓
repository.save()
      ↓
put returned result into cache
```
So you can remember:
```text
@Cacheable  → "If cache has it, don't execute method."
@CachePut   → "Always execute method, then update cache."
@CacheEvict → "Execute method, then remove cache."
```
### For your `updateCustomer()` example
If `repository.save(customer)` reliably returns the **complete, correct updated customer**, `@CachePut` is often convenient:
```java
@CachePut(value = "customers", key = "#customer.id")
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```
If you don't want to risk putting potentially incomplete/stale data into the cache, **evicting** is safer:
```java
@CacheEvict(value = "customers", key = "#customer.id")
public Customer updateCustomer(Customer customer) {
    return repository.save(customer);
}
```Then the next read gets the authoritative value from the database.

%%______________%%
# Cache Aside Advantages
### Easy
Most developers understand it.
---
### Works With Redis
```java
Redis
Caffeine
EhCache
Hazelcast
```
All work well.
---
### Excellent Read Performance
Perfect for:
```text
Customer Profile
Branch Details
Loan Products
Currency Rates
```
---
# Cache Aside Disadvantages
### Stale Data
Most common problem.
```text
DB Updated
Cache Not Updated
```
Wrong data.
---
### Cache Miss Penalty
First request still hits DB.
```text
Miss
↓
DB
↓
Cache
```
---
# Interview Question
### What cache pattern does Spring's @Cacheable implement?
Answer:
> Cache Aside Pattern.
Because the application checks the cache first, loads from the database on a miss, and then stores the result back in the cache.
---
# Interview Question
### Why is Cache Aside popular?
Answer:
- Simple
- Flexible
- Easy to implement
- Works with Redis
- Gives application full control over cache lifecycle
---
# Common Mistake
Developers think:
```java
@Cacheable
```
means:
```text
Spring magically caches everything
```
Wrong.
It is specifically implementing:
```text
Cache Aside
```
with AOP proxies behind the scenes.
---
# Next Topic (Very Important)
Before moving to Redis, we need to understand exactly how Spring implements Cache Aside internally:
### Spring Cache Abstraction
We'll deep dive into:
```java
@EnableCaching
@Cacheable
@CachePut
@CacheEvict
CacheManager
```
and answer:
> How does Spring know when to intercept a method and return data from cache instead of executing the method?
That's where AOP and proxies enter the picture, and it's a favorite senior-level interview topic.