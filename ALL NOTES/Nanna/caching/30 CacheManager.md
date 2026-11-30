---
notion_page_id: 3f5db6aa-17a8-81cf-b5a3-e15ac8096522
---
Perfect. Now we're entering the part that separates:

```text
Developer who uses caching
```

from

```text
Developer who understands caching
```

Because all the annotations:

```java
@Cacheable
@CachePut
@CacheEvict
```

eventually talk to a component called:

# CacheManager

---

# First Question

When Spring sees:

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return repository.findById(id).get();
}
```

How does Spring know whether to store data in:

```text
ConcurrentHashMap
Redis
Caffeine
EhCache
Hazelcast
```

?

Answer:

```text
CacheManager
```

---

# Think of CacheManager as a Factory

```text
                CacheManager
                     |
      +--------------+--------------+
      |              |              |
      v              v              v
  customers      products      accounts
```

Whenever Spring needs a cache:

```java
@Cacheable("customers")
```

Spring asks:

```java
cacheManager.getCache("customers");
```

---

# Real Flow

Suppose:

```java
@Cacheable("customers")
public Customer getCustomer(Long id)
```

Call:

```java
getCustomer(101L);
```

Spring internally does something similar to:

```java
Cache cache =
      cacheManager.getCache("customers");

Customer customer =
      cache.get(101L);
```

---

If found:

```text
Cache Hit
```

return immediately.

---

If not found:

```text
Cache Miss
```

execute method.

Then:

```java
cache.put(101L, customer);
```

---

Everything goes through:

```text
CacheManager
```

---

# Default CacheManager

Suppose you only add:

```java
@EnableCaching
```

and nothing else.

Spring Boot automatically creates:

```text
ConcurrentMapCacheManager
```

---

Internally:

```java
ConcurrentHashMap
```

stores your data.

---

Visualization

```text
Spring Boot
      |
      v
ConcurrentMapCacheManager
      |
      v
ConcurrentHashMap
```

---

# Example

Cache:

```java
@Cacheable("customers")
```

Internally:

```text
customers
      |
      +---- 101 -> Customer
      |
      +---- 102 -> Customer
```

stored in JVM memory.

---

# Important Interview Question

### Is `@Cacheable` tied to Redis?

Answer:

```text
No.
```

`@Cacheable` talks to:

```text
CacheManager
```

and CacheManager decides where data goes.

---

# RedisCacheManager

Suppose project adds:

```xml
<dependency>
    <groupId>
        org.springframework.boot
    </groupId>
    
    <artifactId>
        spring-boot-starter-data-redis
    </artifactId>
</dependency>
```

Now Spring can create:

```text
RedisCacheManager
```

---

Visualization

```text
Spring
   |
   v
RedisCacheManager
   |
   v
Redis
```

---

Now same annotation:

```java
@Cacheable("customers")
```

stores:

```text
customers::101
```

inside Redis.

No code changes.

---

Notice this.

Same annotation:

```java
@Cacheable
```

Different CacheManager:

```text
Local Memory
or
Redis
or
Caffeine
```

---

# Why This Design Is Powerful

Imagine banking application.

Development:

```text
Local Cache
```

Production:

```text
Redis
```

---

Business code stays same.

```java
@Cacheable("customers")
```

never changes.

Only CacheManager changes.

---

# Multiple Caches

Suppose:

```java
@Cacheable("customers")
```

and

```java
@Cacheable("accounts")
```

and

```java
@Cacheable("branches")
```

---

CacheManager manages all of them.

Visualization:

```text
RedisCacheManager
      |
      +------ customers
      |
      +------ accounts
      |
      +------ branches
```

---

# Custom CacheManager Bean

You can explicitly create one.

Example:

```java
@Configuration
@EnableCaching
public class CacheConfig {

    @Bean
    public CacheManager cacheManager() {

        return new ConcurrentMapCacheManager(
                "customers",
                "accounts",
                "branches"
        );
    }
}
```

---

Now Spring uses:

```text
ConcurrentMapCacheManager
```

for those caches.

---

# Banking Example

Suppose:

```java
@Cacheable("interestRates")
```

and

```java
@Cacheable("loanRules")
```

---

CacheManager creates:

```text
interestRates Cache
loanRules Cache
```

and manages them.

---

# What Happens If Cache Doesn't Exist?

Call:

```java
@Cacheable("customers")
```

Spring asks:

```java
cacheManager.getCache("customers");
```

---

If cache exists:

```text
Use It
```

---

If not:

Many cache managers automatically create it.

```text
customers Cache Created
```

---

# Real Enterprise Redis Setup

Usually:

```text
Application
      |
      v
RedisCacheManager
      |
      v
Redis
```

---

Request:

```java
getCustomer(101L)
```

---

Spring:

```java
cacheManager
    .getCache("customers")
```

---

Redis:

```text
customers::101
```

---

Return value.

---

# Common Interview Question

### What is CacheManager?

CacheManager is the central abstraction responsible for creating, managing, and providing cache instances. Spring caching annotations such as `@Cacheable`, `@CachePut`, and `@CacheEvict` interact with caches through the CacheManager.

---

# Another Interview Question

### Can the same `@Cacheable` annotation work with Redis and local memory?

Yes.

Because `@Cacheable` is independent of the cache implementation. The actual storage mechanism is determined by the configured CacheManager, such as `ConcurrentMapCacheManager`, `RedisCacheManager`, `CaffeineCacheManager`, or `EhCacheCacheManager`.

---

# Mental Model

Whenever you see:

```java
@Cacheable("customers")
```

imagine:

```text
@Cacheable
      |
      v
CacheManager
      |
      v
Specific Cache
      |
      v
Redis / Memory / Caffeine
```

This mental model will help you understand almost every caching configuration in Spring.

---

## What Comes Next?

Now that you understand **CacheManager**, the next most important practical topic is:

```text
RedisCacheManager
        +
TTL Configuration
        +
Serialization
```

Because in real enterprise projects, the first production issue people hit is:

```text
Why is Redis storing unreadable binary data?
```

or

```text
Why is my cache not expiring?
```

Those are directly related to Redis serialization and cache configuration.