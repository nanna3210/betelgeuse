---
notion_page_id: 3f5db6aa-17a8-817c-88b0-e14c0e4c9ba8
---
Excellent. What I showed earlier is enough for small projects, but in **real enterprise banking/e-commerce applications**, the Redis configuration is much richer.

Below is an enterprise-grade `RedisConfig` with explanations of every feature.

---

# Enterprise Redis Configuration

```text
RedisConfig
│
├── RedisConnectionFactory
│
├── RedisTemplate
│
├── RedisCacheManager
│
├── ObjectMapper
│
├── Serialization
│
├── Connection Pool
│
├── Cache Configuration
│
├── TTL Per Cache
│
├── Key Prefix
│
├── Transaction Support
│
├── Null Value Handling
│
├── Cache Statistics
│
└── Monitoring
```

---

# 1. RedisConnectionFactory

This creates the connection to Redis.

Spring Boot automatically creates one.

```java
@Bean
public RedisConnectionFactory redisConnectionFactory() {
    return new LettuceConnectionFactory();
}
```

For production we customize it.

```java
@Bean
public RedisConnectionFactory redisConnectionFactory() {

    RedisStandaloneConfiguration configuration =
            new RedisStandaloneConfiguration();

    configuration.setHostName("localhost");
    configuration.setPort(6379);
    configuration.setPassword("password");

    return new LettuceConnectionFactory(configuration);
}
```

---

## Why customize?

Suppose

```text
Development

localhost:6379
```

Production

```text
Redis Cluster
```

or

```text
AWS Elastic Cache
```

or

```text
Azure Redis
```

Need different configuration.

---

# 2. Connection Pool

Without pooling

```text
Application

↓

Create Connection

↓

Redis

↓

Destroy Connection
```

Every request creates a connection.

Very slow.

---

With Pool

```text
Connection Pool

──────────────

Connection 1

Connection 2

Connection 3

Connection 4

──────────────
```

Application borrows

↓

Uses

↓

Returns

Much faster.

---

Example

```java
@Bean
public LettuceClientConfiguration lettuceClientConfiguration() {

    GenericObjectPoolConfig<?> pool =
            new GenericObjectPoolConfig<>();

    pool.setMaxTotal(20);

    pool.setMaxIdle(10);

    pool.setMinIdle(5);

    return LettucePoolingClientConfiguration.builder()
            .poolConfig(pool)
            .build();
}
```

---

## Interview Question

Why connection pool?

Answer

> Creating TCP connections repeatedly is expensive. A connection pool reuses existing connections, reducing latency and improving throughput.

---

# 3. JSON Serialization

Never use Java Serialization.

Bad

```text
¬ísr...
```

Good

```json
{
   "id":101,
   "name":"John"
}
```

Configuration

```java
ObjectMapper mapper = new ObjectMapper();

mapper.registerModule(new JavaTimeModule());

mapper.findAndRegisterModules();
```

Supports

- LocalDate
    
- LocalDateTime
    
- Instant
    
- Optional
    
- Java Records
    

---

# 4. RedisTemplate

Enterprise template

```java
@Bean
public RedisTemplate<String,Object> redisTemplate(
        RedisConnectionFactory factory){

    RedisTemplate<String,Object> template =
            new RedisTemplate<>();

    template.setConnectionFactory(factory);

    template.setKeySerializer(new StringRedisSerializer());

    template.setValueSerializer(
            new GenericJackson2JsonRedisSerializer());

    template.setHashKeySerializer(
            new StringRedisSerializer());

    template.setHashValueSerializer(
            new GenericJackson2JsonRedisSerializer());

    return template;
}
```

---

# 5. Multiple Cache TTL

Very common interview question.

Instead of

```text
Everything

↓

10 minutes
```

Use

```text
OTP

5 minutes

Customer

30 minutes

Product

1 hour

Configuration

24 hours
```

Example

```java
@Bean
public RedisCacheManager cacheManager(
        RedisConnectionFactory factory){

    Map<String,RedisCacheConfiguration> cacheConfig =
            new HashMap<>();

    cacheConfig.put(
            "otp",
            RedisCacheConfiguration.defaultCacheConfig()
                    .entryTtl(Duration.ofMinutes(5)));

    cacheConfig.put(
            "customer",
            RedisCacheConfiguration.defaultCacheConfig()
                    .entryTtl(Duration.ofMinutes(30)));

    cacheConfig.put(
            "product",
            RedisCacheConfiguration.defaultCacheConfig()
                    .entryTtl(Duration.ofHours(1)));

    return RedisCacheManager.builder(factory)
            .withInitialCacheConfigurations(cacheConfig)
            .build();
}
```

Now

```java
@Cacheable("otp")
```

↓

TTL

```text
5 min
```

while

```java
@Cacheable("product")
```

↓

TTL

```text
1 hour
```

---

# 6. Key Prefix

Without prefix

```text
101

102

103
```

Impossible to know

Which cache?

---

With prefix

```text
customer::101

product::101

otp::user123
```

Much cleaner.

Configuration

```java
.computePrefixWith(cacheName ->
        "bank::"+cacheName+"::")
```

Result

```text
bank::customer::101
```

---

# 7. Disable Null Values

```java
.disableCachingNullValues()
```

Suppose

```text
Customer

999
```

doesn't exist.

Without this

Redis stores

```text
999

↓

NULL
```

Later customer created.

Redis still returns

```text
NULL
```

Bad.

---

# 8. Transaction Support

```java
.transactionAware()
```

Example

```text
Save Customer

↓

Save Account

↓

Update Cache
```

If transaction rolls back,

cache should also roll back.

Otherwise

```text
Database

Old Value

Cache

New Value
```

Inconsistent.

---

# 9. Cache Statistics

Enable statistics.

Useful for monitoring.

You can see

```text
Cache Hits

Cache Misses

Evictions

Puts

Deletes
```

Very useful in production.

---

# 10. Compression

Suppose

Customer object

```text
30 KB
```

One million customers

```text
30 GB
```

Huge memory.

Compression

↓

Maybe

```text
8 GB
```

Large companies compress Redis values.

---

# 11. Monitoring

Use

Spring Boot Actuator

Micrometer

Prometheus

Grafana

Monitor

```text
Redis Connected

Cache Hit Rate

Latency

Memory Usage

Evictions

Expired Keys

Network I/O
```

---

# 12. Redis Sentinel

Single Redis

```text
Application

↓

Redis
```

If Redis crashes

Everything stops.

Sentinel

```text
Master

↓

Replica 1

↓

Replica 2
```

Master dies

↓

Replica promoted automatically.

---

# 13. Redis Cluster

Instead of one Redis

```text
Redis-1

Redis-2

Redis-3

Redis-4

Redis-5
```

Data distributed.

Advantages

- High availability
    
- Horizontal scaling
    
- Automatic sharding
    

---

# 14. Security

Production Redis should use

```properties
spring.data.redis.username=myuser
spring.data.redis.password=StrongPassword
spring.data.redis.ssl.enabled=true
```

Never expose Redis publicly without authentication.

---

# 15. Timeout Configuration

```yaml
spring:
  data:
    redis:
      timeout: 5s
```

Prevents your application from hanging indefinitely if Redis becomes slow or unreachable.

---

# Final Enterprise Architecture

```text
                  Spring Boot

                        │

        @Cacheable / @CachePut / @CacheEvict

                        │

                RedisCacheManager

                        │

             RedisConnectionFactory

                        │

            Lettuce Connection Pool

                        │

        String + JSON Serialization

                        │

       Per-Cache TTL + Key Prefixes

                        │

         Redis Cluster / Sentinel

                        │

     Monitoring + Metrics + Security
```

## What senior developers usually add

Beyond the basics, senior teams often implement:

- **Per-cache TTLs** based on business requirements.
    
- **Custom `KeyGenerator`** to create consistent, collision-free cache keys.
    
- **`CacheErrorHandler`** so Redis outages don't crash the application; the app falls back to the database.
    
- **`RedisMessageListenerContainer`** with Pub/Sub for cache invalidation across multiple application instances.
    
- **Read/write separation** using Redis replicas for read-heavy workloads.
    
- **Sentinel or Cluster** for high availability and failover.
    
- **Observability** with Micrometer, Actuator, Prometheus, and Grafana.
    
- **Security** with authentication, TLS, and network isolation.
    
- **Compression** for large cached payloads to reduce memory usage.
    

This is the kind of Redis configuration and architecture commonly seen in large-scale systems such as banking, e-commerce, and SaaS platforms.