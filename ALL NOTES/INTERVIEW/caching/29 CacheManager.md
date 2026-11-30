---
notion_page_id: 3f5db6aa-17a8-81b3-866f-e636f266c647
---
# CacheManager in Spring Boot

`CacheManager` is the central abstraction of Spring's caching framework. It acts as the **factory and coordinator for caches** used by the application.

When a method is annotated with `@Cacheable`, `@CachePut`, or `@CacheEvict`, Spring does not interact directly with Redis, Caffeine, Ehcache, or any other cache provider. Instead, it communicates through a `CacheManager`.

```text
Application Code
       |
       v
Spring Cache Abstraction
       |
       v
CacheManager
       |
       v
Redis / Caffeine / Ehcache / Hazelcast
```

The purpose of this abstraction is to decouple application code from the underlying caching technology.

---

## A Simple Example

Consider a service that retrieves product information.

```java
@Service
public class ProductService {

    @Cacheable("products")
    public Product getProduct(Long id) {
        return productRepository.findById(id).orElseThrow();
    }
}
```

When `getProduct(1)` is called:

1. Spring intercepts the call.
    
2. It asks the `CacheManager` for a cache named `"products"`.
    
3. Spring checks whether the value already exists.
    
4. If found, the cached value is returned.
    
5. Otherwise the method executes and the result is stored in the cache.
    

Conceptually:

```java
Cache cache = cacheManager.getCache("products");
```

The application developer rarely calls `CacheManager` directly, but Spring uses it constantly behind the scenes.

---

# Why CacheManager Exists

Without `CacheManager`, every service would need cache-specific code.

For Redis:

```java
redisTemplate.opsForValue().get(key);
```

For Caffeine:

```java
caffeineCache.get(key);
```

For Ehcache:

```java
ehcache.get(key);
```

Application code becomes tightly coupled to a particular caching technology.

With Spring:

```java
@Cacheable("products")
public Product getProduct(Long id)
```

The service remains unchanged even if the caching provider changes.

---

# Types of CacheManager

Spring provides several implementations.

## ConcurrentMapCacheManager

An in-memory cache stored inside the JVM.

```java
@Bean
public CacheManager cacheManager() {
    return new ConcurrentMapCacheManager("products");
}
```

Characteristics:

- Very simple
    
- No external dependency
    
- Data lost on restart
    
- Not suitable for microservices
    

---

## CaffeineCacheManager

Uses the Caffeine caching library.

```java
@Bean
public CacheManager cacheManager() {
    return new CaffeineCacheManager("products");
}
```

Characteristics:

- Extremely fast
    
- Supports TTL
    
- Supports size limits
    
- Local to one service instance
    

---

## RedisCacheManager

Most common in microservices.

```java
@Bean
public CacheManager cacheManager(
        RedisConnectionFactory factory) {

    return RedisCacheManager.builder(factory)
            .build();
}
```

Characteristics:

- Distributed cache
    
- Shared across service instances
    
- Supports TTL
    
- Scales well
    

Architecture:

```text
Service A
     \
      \
       Redis
      /
     /
Service B
```

All instances see the same cached data.

---

# CacheManager and TTL

A `CacheManager` often controls expiration policies.

Example:

```java
@Bean
public RedisCacheManager cacheManager(
        RedisConnectionFactory factory) {

    RedisCacheConfiguration config =
        RedisCacheConfiguration.defaultCacheConfig()
            .entryTtl(Duration.ofMinutes(30));

    return RedisCacheManager.builder(factory)
            .cacheDefaults(config)
            .build();
}
```

Now every cache entry expires after 30 minutes.

```text
Product Cache
-------------
TTL = 30 min
```

---

# Multiple Cache Configurations

Different data often requires different TTLs.

For example:

|Cache|TTL|
|---|---|
|Products|1 hour|
|Users|15 min|
|Countries|24 hours|

RedisCacheManager supports this:

```java
@Bean
public RedisCacheManager cacheManager(
        RedisConnectionFactory factory) {

    Map<String, RedisCacheConfiguration> configs =
            new HashMap<>();

    configs.put(
        "products",
        RedisCacheConfiguration.defaultCacheConfig()
            .entryTtl(Duration.ofHours(1))
    );

    configs.put(
        "users",
        RedisCacheConfiguration.defaultCacheConfig()
            .entryTtl(Duration.ofMinutes(15))
    );

    return RedisCacheManager.builder(factory)
            .withInitialCacheConfigurations(configs)
            .build();
}
```

---

# CacheManager and Cache Eviction

When data changes, stale cache entries must be removed.

```java
@CacheEvict(
    value = "products",
    key = "#id"
)
public void updateProduct(Long id) {
    ...
}
```

Flow:

```text
Update Product
      |
      v
Database Updated
      |
      v
Cache Entry Removed
      |
      v
Next Request Rebuilds Cache
```

The `CacheManager` performs the eviction operation on the appropriate cache provider.

---

# CacheManager in a Microservice Architecture

In modern Spring Boot microservices, the most common setup is:

```text
Microservice Instances
          |
          v
    CacheManager
          |
          v
 RedisCacheManager
          |
          v
      Redis
```

The service code knows only about Spring's cache abstraction.

`CacheManager` knows how to interact with Redis.

Redis stores the actual data.

This separation is one of the main reasons Spring's caching support remains portable and easy to maintain.

In essence, **CacheManager is the bridge between Spring's cache annotations and the underlying cache technology**, providing a uniform way to create, access, update, and evict caches regardless of whether the backing store is Redis, Caffeine, Ehcache, or another provider.