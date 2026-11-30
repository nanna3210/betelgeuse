---
notion_page_id: 3f5db6aa-17a8-8194-bfa7-da5e02aec647
---
Excellent feedback, Nanna.

For **you specifically**, a theory-heavy approach is not optimal because you're a backend developer preparing for real enterprise development and interviews.

From now on, I suggest we learn caching in this format:

---

# Lesson Structure

## 1. Problem Statement

Banking scenario.

Example:

> Customer profile API is taking 2 seconds because every request hits MySQL.

---

## 2. Without Cache (Java Code)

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

Flow:

```text
Request
   ↓
Service
   ↓
MySQL
```

Every request hits DB.

---

## 3. Performance Problem

```text
Request 1 -> DB
Request 2 -> DB
Request 3 -> DB
Request 4 -> DB
```

Same customer.

Same query.

Same result.

Waste of resources.

---

## 4. Apply Cache (Code)

```java
@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository repository;

    @Cacheable(value = "customers", key = "#customerId")
    public Customer getCustomer(Long customerId) {

        System.out.println("Fetching from DB");

        return repository.findById(customerId)
                .orElseThrow();
    }
}
```

---

## 5. Runtime Execution

### First Request

```java
customerService.getCustomer(101L);
```

Output:

```text
Fetching from DB
```

Cache Miss.

---

### Second Request

```java
customerService.getCustomer(101L);
```

Output:

```text
(no log)
```

Cache Hit.

Returned from cache.

---

## 6. Internal Spring Flow

```mermaid
flowchart LR

A[Controller]
--> B[Spring Proxy]

B --> C{Cache Exists?}

C -->|Yes| D[Return Cache]

C -->|No| E[Execute Method]

E --> F[DB]

F --> G[Store in Cache]

G --> D
```

---

## 7. Interview Question

### How does `@Cacheable` work internally?

Answer:

Spring creates an AOP proxy around the bean.

When the method is invoked:

1. Proxy checks cache.
    
2. If key exists, return cached value.
    
3. If key doesn't exist, execute method.
    
4. Store result in cache.
    
5. Return result.
    

---

## 8. Production Banking Version

```java
@Cacheable(
        value = "customers",
        key = "#customerId",
        unless = "#result == null"
)
public Customer getCustomer(Long customerId) {
    return repository.findById(customerId)
            .orElse(null);
}
```

Avoid caching nulls.

---

## 9. Common Mistakes

### Mistake #1

```java
this.getCustomer(101L);
```

inside same class.

Cache won't work.

We'll learn why.

---

### Mistake #2

```java
@Cacheable
private Customer getCustomer(Long id)
```

Won't work.

Proxy cannot intercept private methods.

---

### Mistake #3

Wrong cache key.

```java
@Cacheable("customers")
```

without understanding key generation.

---

## 10. Enterprise Version

Redis Configuration

```java
@Configuration
@EnableCaching
public class CacheConfig {

    @Bean
    public RedisCacheConfiguration redisCacheConfiguration() {

        return RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofMinutes(10));
    }
}
```

---

## 11. Interview Traps

### Difference between:

```java
@Cacheable
```

and

```java
@CachePut
```

### Why self-invocation doesn't work?

### Why private methods cannot be cached?

### How does Spring generate cache keys?

---

# New Roadmap

Instead of:

```text
Theory
Theory
Theory
```

We'll do:

```text
Problem
↓
Java Code
↓
Execution Flow
↓
Spring Internal Mechanism
↓
Banking Scenario
↓
Interview Questions
↓
Production Version
```

which is much closer to how senior Spring Boot developers learn.

Great question. To understand `@Cacheable`, you need to know that Spring is not doing any magic inside your method. It actually intercepts the method call **before the method executes**.

Consider this code:

```java
@Cacheable(value = "customers", key = "#customerId")
public Customer getCustomer(Long customerId) {

    System.out.println("Fetching from DB");

    return repository.findById(customerId)
            .orElseThrow();
}
```

When Spring starts, it sees the `@Cacheable` annotation and creates a **proxy** around your service bean.

Conceptually, Spring transforms your code into something like:

```java
public Customer getCustomer(Long customerId) {

    String key = "customers::" + customerId;

    Customer cachedCustomer = redis.get(key);

    if(cachedCustomer != null) {
        return cachedCustomer;
    }

    Customer customer = repository.findById(customerId)
                                  .orElseThrow();

    redis.put(key, customer);

    return customer;
}
```

Your actual method is only executed when the cache does not contain the data.

Suppose you call:

```java
getCustomer(101L);
```

Spring first evaluates:

```java
key = "#customerId"
```

which becomes:

```text
101
```

The cache name is:

```text
customers
```

So the final Redis key becomes something like:

```text
customers::101
```

Spring then asks Redis:

```text
GET customers::101
```

If Redis returns a value, Spring immediately returns it to the caller and your method never executes.

If Redis does not have the key, Spring executes:

```java
repository.findById(101L)
```

gets the customer, stores it in Redis, and then returns it.

---

Now let's talk about **what is actually stored in Redis**.

Redis fundamentally stores data as:

```text
Key -> Value
```

The key is always a string.

Example:

```text
customers::101
```

The value is usually a serialized version of your Java object.

Suppose your entity is:

```java
public class Customer {

    private Long id;
    private String name;
    private String email;
}
```

The object in memory looks like:

```java
Customer(
    id=101,
    name="Nanna Dash",
    email="nanna@gmail.com"
)
```

Spring cannot store a Java object directly in Redis.

It must serialize it first.

Depending on configuration, it may store:

```json
{
  "id":101,
  "name":"Nanna Dash",
  "email":"nanna@gmail.com"
}
```

or binary data.

A common configuration uses JSON serialization.

For example:

```java
@Bean
public RedisCacheConfiguration cacheConfiguration() {

    return RedisCacheConfiguration.defaultCacheConfig()
        .serializeValuesWith(
            RedisSerializationContext.SerializationPair
                .fromSerializer(
                    new GenericJackson2JsonRedisSerializer()
                )
        );
}
```

With this configuration, Redis stores JSON.

If you open Redis CLI and run:

```bash
GET customers::101
```

you may see something similar to:

```json
{
  "@class":"com.demo.Customer",
  "id":101,
  "name":"Nanna Dash",
  "email":"nanna@gmail.com"
}
```

---

Now let's see the complete request flow.

The first request:

```java
getCustomer(101)
```

results in:

```text
Spring Proxy
      |
      v
Redis Lookup
      |
      v
Cache Miss
      |
      v
Database Query
      |
      v
Customer Object
      |
      v
Serialize to JSON
      |
      v
Store in Redis
      |
      v
Return Response
```

The second request:

```java
getCustomer(101)
```

results in:

```text
Spring Proxy
      |
      v
Redis Lookup
      |
      v
Cache Hit
      |
      v
Deserialize JSON
      |
      v
Customer Object
      |
      v
Return Response
```

Notice that:

```java
System.out.println("Fetching from DB");
```

does not execute on the second request because the method itself is never called.

---

One important interview point is that `@Cacheable` works through **Spring AOP proxies**.

The proxy sits between the caller and your method:

```text
Controller
    |
    v
Spring Proxy
    |
    +--> Redis Check
    |
    +--> Actual Method
```

That's why a call like this may not work as expected:

```java
@Service
public class CustomerService {

    @Cacheable("customers")
    public Customer getCustomer(Long id) {
        ...
    }

    public void process() {
        getCustomer(101L); // self-invocation
    }
}
```

Here `process()` is calling `getCustomer()` inside the same object, bypassing the proxy. Since the proxy is skipped, caching is skipped too. This is one of the most commonly asked Spring interview questions.

So internally, `@Cacheable` is essentially:

1. Spring creates a proxy.
    
2. Proxy generates a cache key.
    
3. Proxy checks Redis.
    
4. On cache hit, it returns the cached value.
    
5. On cache miss, it executes the method.
    
6. Result is serialized and stored in Redis.
    
7. Future calls are served directly from Redis without executing the method.