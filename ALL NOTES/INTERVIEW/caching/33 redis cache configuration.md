---
notion_page_id: 3f5db6aa-17a8-81a1-9725-d192ccdb1882
---
A production-grade `RedisConfig` depends on **which Redis client you're using**. In Spring Boot, there are two common scenarios:

- **Spring Boot 3.x (Recommended)** → Uses **Lettuce** (default client)
    
- **Spring Boot 2.x** → Also defaults to Lettuce unless you explicitly use Jedis.
    

Below is a production-ready configuration for **Spring Boot 3.x + Spring Data Redis + Lettuce**.

---

# 1. Maven Dependency

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis</artifactId>
</dependency>
```

---

# 2. application.yml

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379
      password:
      timeout: 60000
```

Or if you're using Docker:

```yaml
spring:
  data:
    redis:
      host: redis
      port: 6379
```

---

# 3. RedisConfig.java

```java
package com.example.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.cache.RedisCacheConfiguration;
import org.springframework.data.redis.cache.RedisCacheManager;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.serializer.*;

import java.time.Duration;

@Configuration
public class RedisConfig {

    @Bean
    public RedisTemplate<String, Object> redisTemplate(
            RedisConnectionFactory connectionFactory) {

        RedisTemplate<String, Object> template = new RedisTemplate<>();

        template.setConnectionFactory(connectionFactory);

        ObjectMapper mapper = new ObjectMapper();
        mapper.registerModule(new JavaTimeModule());

        GenericJackson2JsonRedisSerializer serializer =
                new GenericJackson2JsonRedisSerializer(mapper);

        template.setKeySerializer(new StringRedisSerializer());
        template.setValueSerializer(serializer);

        template.setHashKeySerializer(new StringRedisSerializer());
        template.setHashValueSerializer(serializer);

        template.afterPropertiesSet();

        return template;
    }

    @Bean
    public RedisCacheManager cacheManager(
            RedisConnectionFactory connectionFactory) {

        RedisCacheConfiguration configuration =
                RedisCacheConfiguration.defaultCacheConfig()
                        .entryTtl(Duration.ofMinutes(10))
                        .serializeKeysWith(
                                RedisSerializationContext.SerializationPair
                                        .fromSerializer(new StringRedisSerializer()))
                        .serializeValuesWith(
                                RedisSerializationContext.SerializationPair
                                        .fromSerializer(new GenericJackson2JsonRedisSerializer()))
                        .disableCachingNullValues();

        return RedisCacheManager.builder(connectionFactory)
                .cacheDefaults(configuration)
                .transactionAware()
                .build();
    }

}
```

---

# What does this configuration do?

## 1. RedisTemplate

```java
@Bean
RedisTemplate<String, Object>
```

This bean allows you to directly communicate with Redis.

Example

```java
redisTemplate.opsForValue().set("name", "Nanna");
```

---

## 2. StringRedisSerializer

```java
template.setKeySerializer(new StringRedisSerializer());
```

Without it

Redis stores keys like

```
\xac\xed\x00\x05sr...
```

With it

```
customer:101
```

which is human-readable.

---

## 3. GenericJackson2JsonRedisSerializer

Instead of Java binary serialization,

objects are stored as JSON.

Instead of

```
¬ísr....
```

Redis stores

```json
{
  "id":101,
  "name":"John",
  "city":"Delhi"
}
```

This is much easier to inspect and interoperable with other languages.

---

## 4. Cache Manager

```java
@Bean
RedisCacheManager
```

Spring Cache (`@Cacheable`, `@CachePut`, `@CacheEvict`) uses this bean.

Example

```java
@Cacheable("customers")
public Customer getCustomer(Long id)
```

Without a `CacheManager`, these annotations have no backing implementation.

---

## 5. TTL

```java
.entryTtl(Duration.ofMinutes(10))
```

Every cache entry expires after 10 minutes.

Example

```
customer:101
```

After 10 minutes

```
Deleted automatically
```

---

## 6. Disable Null Caching

```java
.disableCachingNullValues()
```

Suppose

```java
repository.findById(100);
```

returns

```java
null
```

Spring won't cache the null.

Otherwise,

```
customer:100 -> null
```

would be cached, and even after the customer is created later, the cache could continue returning `null` until it expires.

---

# How `@Cacheable` Uses This Configuration

```java
@Service
public class CustomerService {

    @Cacheable(value = "customers", key = "#id")
    public Customer getCustomer(Long id) {

        System.out.println("Fetching from DB");

        return repository.findById(id).orElseThrow();
    }
}
```

### First Call

```
GET /customers/1

↓

Redis Miss

↓

Database

↓

Redis

↓

Return Response
```

### Second Call

```
GET /customers/1

↓

Redis Hit

↓

Return Response
```

Database isn't queried again until the cache entry expires or is evicted.

---

# Production Improvements

For enterprise applications, you can extend this configuration with:

- **Different TTLs per cache** (e.g., OTP: 5 min, Customer: 30 min, Product: 1 hour).
    
- **Lettuce connection pooling** for high throughput.
    
- **Redis Sentinel** for high availability.
    
- **Redis Cluster** for horizontal scaling.
    
- **Compression** of large cached objects.
    
- **Cache statistics and monitoring** using Micrometer and Actuator.
    
- **Key prefixing** to avoid collisions between applications.
    
- **Custom serialization** with a shared `ObjectMapper` configured consistently across the application.
    

This configuration is a solid, production-ready starting point for most Spring Boot applications using Redis as a cache.