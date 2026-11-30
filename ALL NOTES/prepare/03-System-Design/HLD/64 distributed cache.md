Main **Distributed Cache** ke baare mein detail se Hindi mein, English font mein explain karunga, jaisa ki aapne kaha, sirf question ke context par focus karke aur previous server-side cache discussion ke context mein. Distributed cache ek advanced caching technique hai jo multiple servers ya nodes par data store karta hai taaki high availability, scalability, aur fast access mile. Main iske working, types, advantages, disadvantages, aur ek example doonga jahan 10 requests distributed cache ke saath process hote hain. Saath hi, ek Mermaid diagram provide karunga jo distributed cache ke flow ko visually represent karega. Information reliable sources (jaise Redis Cluster, AWS ElastiCache, aur tech blogs) se verify ki gayi hai taaki jawab accurate aur comprehensive ho.

---

### Distributed Cache Kya Hota Hai?
Distributed Cache ek caching system hai jismein data multiple servers ya nodes par geographically ya logically distributed hota hai, unlike single server-side cache jo ek hi machine par hota hai. Ye cache high-performance, scalable applications ke liye design kiya gaya hai jahan ek single cache server se kaam nahi chalta, jaise large-scale web apps (e.g., Amazon, Netflix). Distributed cache data ko shards (partitions) mein divide karta hai aur multiple nodes par store karta hai, taaki load balance ho aur single point of failure na rahe.

**Simple Udaaharan**: Ek e-commerce website ke product catalog ka JSON data Redis Cluster mein distributed cache ke roop mein store hota hai, jismein 3 nodes hain (Node A, B, C). Jab user product page visit karta hai, request kisi bhi node par ja sakta hai, aur data jaldi milta hai bina central database query ke. Agar ek node fail ho jata hai, to doosre nodes data serve karte hain.

**Distributed Cache vs Server-Side Cache**:
- **Server-Side Cache**: Data ek server par store hota hai (e.g., single Redis instance).
- **Distributed Cache**: Data multiple servers/nodes par spread hota hai (e.g., Redis Cluster, Memcached grid), offering better scalability aur fault tolerance.

---

### Distributed Cache Kaise Kaam Karta Hai?
Distributed cache ka process steps mein samajh sakte hain:
1. **Client Request**: Client (browser, app) ek resource (jaise API response, product data) ke liye request bhejta hai.
2. **Cache Lookup**:
   - Load balancer ya client library request ko appropriate cache node par route karta hai, usually hash-based (e.g., key ke hash se node select hota hai).
   - **Cache Hit**: Agar data node par hai, to turant client ko return hota hai (e.g., 10-50ms).
   - **Cache Miss**: Agar data node par nahi hai, to backend server (ya database) se fetch hota hai.
3. **Data Sharding**: Data ko partitions (shards) mein divide kiya jata hai aur alag-alag nodes par store hota hai, using consistent hashing ya similar algorithms.
4. **Store in Cache**: Cache miss ke baad, fetched data corresponding node par store hota hai with TTL (Time to Live).
5. **Replication (Optional)**: Kuch systems (jaise Redis Cluster) data ko multiple nodes par replicate karte hain for redundancy.
6. **Cache Management**: Cache invalidation policies (TTL, LRU, manual) ensure karte hain ki stale data na rahe.

**Key Components**:
- **Nodes**: Multiple servers ya instances (e.g., Redis Cluster ke nodes).
- **Sharding**: Data ko nodes ke beech divide karne ka mechanism (e.g., consistent hashing).
- **Replication**: Data ko multiple nodes par backup ke liye store karna.
- **Tools**: Redis Cluster, Memcached, AWS ElastiCache, Hazelcast, Apache Ignite.

**Udaaharan**: Ek social media app ke user profile data Redis Cluster mein 3 nodes par distributed hai. Jab user profile page kholta hai, request Node B par jata hai (hash-based), aur data 20ms mein milta hai, database ke 500ms ke bajaye.

---

### Distributed Cache Ke Types
Distributed cache ke kai implementations hote hain:
1. **In-Memory Distributed Cache**:
   - Data RAM mein multiple nodes par store hota hai.
   - Udaaharan: Redis Cluster, Memcached grid.
   - Fastest, lekin memory-limited.
2. **Distributed Key-Value Stores**:
   - Key-value pair format mein data store (e.g., DynamoDB, Apache Ignite).
   - Udaaharan: AWS ElastiCache for Redis.
   - Scalable aur flexible.
3. **Distributed Object Cache**:
   - Complex objects cache karne ke liye (e.g., Hazelcast).
   - Udaaharan: Java objects in-memory grid mein store.
   - App-specific use cases ke liye.
4. **Hybrid Cache**:
   - In-memory aur disk-based caching ka combination.
   - Udaaharan: Redis with persistence enabled.
   - Balanced speed aur storage.

---

### Advantages of Distributed Cache
1. **High Scalability**: Multiple nodes data handle karte hain, supporting millions of requests (e.g., Netflix ke streaming data ke liye).
2. **Fault Tolerance**: Ek node fail hone par doosre nodes data serve karte hain, ensuring high availability.
3. **Low Latency**: Data nodes geographically distributed hote hain (e.g., AWS ElastiCache regions), reducing TTFB.
4. **Reduced Backend Load**: Database queries kam hote hain, backend servers free hote hain.
5. **Flexible**: Sharding aur replication ke through large-scale apps ke liye customizable.

---

### Disadvantages of Distributed Cache
1. **Complexity**: Setup, maintenance, aur sharding/replication manage karna complex hai compared to single server-side cache.
2. **Data Consistency Issues**: Distributed systems mein eventual consistency se data mismatch ho sakta hai (e.g., cache aur DB sync na ho).
3. **High Cost**: Multiple nodes ke liye zyada infrastructure (RAM, servers) chahiye, jo expensive hai.
4. **Cache Miss Penalty**: Agar data kisi node par nahi hai, to backend fetch slow ho sakta hai.
5. **Invalidation Challenges**: Distributed nodes par cache invalidate karna tricky hai, stale data ka risk hota hai.

---

### Example: Distributed Cache with 10 Requests
**Scenario**: Ek e-commerce website ke product catalog (/product/123) ka JSON data Redis Cluster mein distributed cache ke roop mein store hai, 3 nodes (A, B, C) ke saath, TTL 5 minutes. 10 users same product page ke liye requests bhejte hain, aur cache key hash-based node par route hota hai.

**Distribution**:
- Assume cache key “product:123” ka hash Node B par map hota hai.
- **Request 1**: Cache miss (data Node B par nahi), server database se JSON fetch karta hai (500ms), Node B par store karta hai.
- **Request 2-10**: Cache hit (data Node B par hai), JSON turant milta hai (20ms).
- **Outcome**:
  - Cache Hit: 9 requests (2-10) → 20ms each, total ~180ms.
  - Cache Miss: 1 request (1) → 500ms.
  - Total time: ~680ms vs 5000ms (10 database queries).
- **Impact**: Database load 90% kam hota hai, TTFB ~20ms for most requests, aur Node B ke fail hone par Node A ya C replicate data serve kar sakte hain.

**Real-World Context**: Amazon product pages ke data Redis Cluster ya AWS ElastiCache mein distributed cache ke roop mein store hote hain, jahan millions of requests jaldi serve hote hain.

**Redis Cluster Config Example** (Pseudo-code):
```python
import redis
redis_cluster = redis.RedisCluster(hosts=['nodeA', 'nodeB', 'nodeC'], port=6379)

# Check cache
cache_key = "product:123"
response = redis_cluster.get(cache_key)

if response:
    return response  # Cache hit
else:
    # Cache miss, fetch from database
    response = db.query("SELECT * FROM products WHERE id=123")
    redis_cluster.setex(cache_key, 300, response)  # Cache for 5 min
    return response
```

---

### Mermaid Diagram
Niche ek Mermaid diagram hai jo distributed cache ke flow ko represent karta hai. Ye dikhata hai ki kaise client request multiple cache nodes se serve hoti hai. Diagram Obsidian aur Mermaid-compatible environments ke liye designed hai, aur maine `\n` jaise characters avoid kiye hain taaki parse error na ho.

<xaiArtifact artifact_id="05eb41c6-dca3-41d9-ac35-6f9ec3d3a63b" artifact_version_id="00562292-7c8b-43e5-9b49-893c4d27a027" title="DistributedCachingFlow.mmd" contentType="text/mermaid">

```mermaid
graph TD
    Client[Client Request] --> LB[Load Balancer]
    
    subgraph Distributed_Cache
        NodeA[Cache Node A]
        NodeB[Cache Node B]
        NodeC[Cache Node C]
    end

    subgraph Backend
        Server[Application Server]
        DB[Database]
    end

    LB -->|Hash-based Routing| NodeA
    LB -->|Hash-based Routing| NodeB
    LB -->|Hash-based Routing| NodeC
    NodeB -->|Cache Hit| Client
    NodeB -->|Cache Miss| Server
    Server --> DB
    Server -->|Store Response| NodeB
    Server --> Client

    style Client fill:#dfd,stroke:#333
    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style NodeA fill:#bbf,stroke:#333
    style NodeB fill:#bbf,stroke:#333
    style NodeC fill:#bbf,stroke:#333
    style Server fill:#ff9,stroke:#333
    style DB fill:#ff9,stroke:#333
```

</xaiArtifact>

---

### Diagram Explanation
- **Client Request**: User request load balancer par aata hai.
- **Load Balancer**: Request ko hash-based routing ke through appropriate cache node (e.g., Node B) par bhejta hai.
- **Distributed Cache**:
  - **Cache Hit**: Agar data Node B par hai, to client ko turant return hota hai (e.g., 20ms).
  - **Cache Miss**: Agar data nahi hai, to request application server par jata hai.
- **Backend**: Server database se data fetch karta hai (e.g., 500ms), Node B par store karta hai, aur client ko return karta hai.
- **Flow**: Diagram dikhata hai ki distributed cache ke nodes kaise data serve karte hain, aur hash-based routing kaise kaam karta hai.
- **Styling**: Client green (`#dfd`), load balancer pink (`#f9f`), cache nodes blue (`#bbf`), server aur DB yellow (`#ff9`) mein hain.

---

### Sources aur Verification
Jawab ko reliable banane ke liye sources verify kiye hain:
- Redis Cluster aur AWS ElastiCache documentation for distributed caching.
- Tech blogs (Cloudflare, Red Hat) for distributed cache best practices.
- Industry case studies (e-commerce, streaming platforms) for real-world use.

Agar aapko distributed cache ka code example (jaise Redis Cluster setup, AWS ElastiCache), specific tools (Hazelcast, Memcached), ya diagram mein modifications (jaise replication, sharding details) chahiye, to batayein. Main ensure karunga ki jawab detailed, example-driven, aur aapke question ke context mein ho!

________________________________________________________________________
Distributed caching in a Spring Boot project means:

> Multiple application instances share the **same cache storage** instead of keeping separate local in-memory caches.

Typical architecture:

```text
User Request
      ↓
Spring Boot App Instance 1
Spring Boot App Instance 2
Spring Boot App Instance 3
      ↓
      Redis / Hazelcast / Ignite
      ↓
   Shared Cached Data
```

Without distributed caching:

- every instance has its own cache
    
- cache inconsistency happens
    
- scaling becomes difficult
    

With distributed caching:

- all instances read/write the same cache
    
- better scalability
    
- reduced DB load
    
- faster response times
    

---

# Most Common Choice → Redis

In real production Spring Boot systems, the most common distributed cache is:

- Redis
    

Because it is:

- extremely fast
    
- simple
    
- scalable
    
- supports TTL
    
- supports pub/sub
    
- works well with Spring Cache abstraction
    

---

# Where Distributed Cache Is Used

## Example Use Cases

|Use Case|Why Cache|
|---|---|
|Product Catalog|avoid repeated DB calls|
|User Sessions|shared across instances|
|API Responses|reduce latency|
|JWT Blacklist|centralized access|
|Rate Limiting|distributed counters|
|Microservices|reduce service-to-service calls|

---

# Architecture

```text
                ┌───────────────────┐
                │   Client Request  │
                └─────────┬─────────┘
                          ↓
               ┌────────────────────┐
               │ Spring Boot App 1  │
               └─────────┬──────────┘
                         │
                         ↓
                   Cache Lookup
                         │
            ┌────────────┴────────────┐
            │                         │
       Cache Hit                 Cache Miss
            │                         │
            ↓                         ↓
      Return Data                Query Database
                                       │
                                       ↓
                               Store in Redis
                                       │
                                       ↓
                                 Return Result
```

---

# Step-by-Step Implementation

# 1. Add Dependencies

## Maven

```xml
<dependencies>

    <!-- Spring Cache -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-cache</artifactId>
    </dependency>

    <!-- Redis -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-redis</artifactId>
    </dependency>

</dependencies>
```

---

# 2. Run Redis

## Docker

```bash
docker run -d \
  --name redis \
  -p 6379:6379 \
  redis
```

---

# 3. Configure Redis

## application.yml

```yaml
spring:
  data:
    redis:
      host: localhost
      port: 6379

  cache:
    type: redis
```

---

# 4. Enable Caching

## Main Class

```java
@SpringBootApplication
@EnableCaching
public class Application {
}
```

---

# 5. Create Entity

```java
public class Product {

    private Long id;
    private String name;
    private double price;

    // getters setters
}
```

---

# 6. Repository

```java
@Repository
public class ProductRepository {

    public Product findById(Long id) {

        simulateSlowQuery();

        return new Product(id, "Laptop", 50000);
    }

    private void simulateSlowQuery() {
        try {
            Thread.sleep(3000);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
```

---

# 7. Add Cache

## Service Layer

```java
@Service
public class ProductService {

    @Autowired
    private ProductRepository repository;

    @Cacheable(
        value = "products",
        key = "#id"
    )
    public Product getProduct(Long id) {

        System.out.println("Fetching from DB");

        return repository.findById(id);
    }
}
```

---

# How It Works

## First Request

```text
GET /products/1
```

Flow:

```text
Cache Lookup
    ↓
MISS
    ↓
DB Query
    ↓
Store in Redis
    ↓
Return Response
```

Takes:

- ~3 seconds
    

---

## Second Request

```text
GET /products/1
```

Flow:

```text
Cache Lookup
    ↓
HIT
    ↓
Return Cached Response
```

Takes:

- few milliseconds
    

---

# Spring Cache Annotations

## `@Cacheable`

Stores result if absent.

```java
@Cacheable("products")
```

---

## `@CachePut`

Updates cache.

```java
@CachePut(value = "products", key = "#product.id")
public Product update(Product product)
```

---

## `@CacheEvict`

Removes cache.

```java
@CacheEvict(value = "products", key = "#id")
public void delete(Long id)
```

---

# Real Production Configuration

## TTL (Time To Live)

Very important.

Otherwise stale data remains forever.

## Config Example

```java
@Configuration
public class RedisConfig {

    @Bean
    public RedisCacheConfiguration cacheConfiguration() {

        return RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofMinutes(10))
                .disableCachingNullValues();
    }
}
```

---

# Serialization

Redis stores bytes.

Usually use JSON serialization.

```java
@Bean
public RedisCacheManager cacheManager(
        RedisConnectionFactory factory) {

    RedisCacheConfiguration config =
            RedisCacheConfiguration.defaultCacheConfig()
                    .serializeValuesWith(
                            RedisSerializationContext.SerializationPair
                                    .fromSerializer(
                                            new GenericJackson2JsonRedisSerializer()
                                    )
                    );

    return RedisCacheManager.builder(factory)
            .cacheDefaults(config)
            .build();
}
```

---

# Cache Consistency Problems

One of the biggest interview topics.

## Problem

```text
App 1 updates DB
App 2 still serves old cache
```

This causes:

- stale data
    
- inconsistent responses
    

---

# Solutions

|Strategy|Explanation|
|---|---|
|TTL|auto expire|
|Cache Eviction|remove after update|
|Write Through|update DB + cache together|
|Event Driven|Kafka invalidation events|
|Pub/Sub|Redis invalidation|

---

# Real Microservice Pattern

```text
Order Service
      ↓
Updates Product
      ↓
Publishes Kafka Event
      ↓
Inventory Service Receives Event
      ↓
Evicts Redis Cache
```

Often implemented using:

- Apache Kafka
    
- Redis
    

---

# Cache Stampede Problem

Very important production issue.

## Scenario

Cache expires suddenly.

1000 requests hit DB simultaneously.

DB crashes.

---

# Solutions

|Solution|Description|
|---|---|
|Distributed Lock|only one request rebuilds cache|
|Early Refresh|refresh before expiry|
|Random TTL|avoid simultaneous expiry|
|Background Refresh|async warming|

---

# Redis Distributed Lock Example

```java
Boolean success = redisTemplate.opsForValue()
    .setIfAbsent("lock:product:1", "locked", 10, TimeUnit.SECONDS);
```

If lock acquired:

- query DB
    
- rebuild cache
    

Else:

- wait/retry
    

---

# Multi-Level Cache (Advanced)

Production systems often use:

```text
L1 Cache → Local Caffeine
L2 Cache → Redis
L3 → Database
```

Flow:

```text
Request
  ↓
Caffeine Cache
  ↓ miss
Redis Cache
  ↓ miss
Database
```

Benefits:

- ultra fast reads
    
- reduced Redis load
    

---

# Common Pitfalls

# 1. Caching Null Values

Can create bad stale cache.

Avoid:

```java
.disableCachingNullValues()
```

---

# 2. Huge Objects

Large payloads:

- increase memory
    
- network cost
    
- serialization time
    

---

# 3. Wrong Cache Key

Bad:

```java
key = "#root.methodName"
```

Good:

```java
key = "#id"
```

---

# 4. Infinite TTL

Can cause stale data forever.

---

# 5. Cache Penetration

Requests for non-existing data repeatedly hit DB.

Solution:

- cache null briefly
    
- bloom filters
    

---

# Real-Time Example

## E-Commerce Product Service

Without cache:

```text
100k requests
    ↓
100k DB queries
```

DB overloaded.

---

With Redis cache:

```text
100k requests
    ↓
95k served from Redis
    ↓
5k DB queries
```

Massive performance improvement.

---

# Interview-Ready Answer

> Distributed caching is a technique where multiple application instances share a centralized cache like Redis instead of maintaining local in-memory caches. In Spring Boot, we commonly implement it using Spring Cache abstraction with Redis. It improves performance, scalability, and reduces database load. Common challenges include cache consistency, stampede, eviction strategy, serialization, and TTL management.

---

# Common & Tricky Interview Questions

## Why not use local cache?

Because:

- each instance has separate cache
    
- inconsistency in distributed systems
    

---

## Why Redis over Ehcache?

Redis:

- distributed
    
- externalized
    
- scalable
    
- shared across services
    

Ehcache:

- mostly local JVM cache
    

---

## What is cache stampede?

Many requests hit DB simultaneously after cache expiry.

---

## Difference between write-through and cache-aside?

|Pattern|Behavior|
|---|---|
|Cache Aside|app manages cache|
|Write Through|writes happen to cache + DB together|

---

## When should NOT cache?

Avoid caching:

- highly dynamic data
    
- sensitive data
    
- huge payloads
    
- low-read data
    

---

# Recommended Production Stack

For your Spring Boot microservices stack:

| Layer             | Recommendation       |
| ----------------- | -------------------- |
| Distributed Cache | Redis                |
| Local Cache       | Caffeine             |
| Eventing          | Apache Kafka         |
| Observability     | Prometheus + Grafana |
| 



# Non-Distributed Cache vs Distributed Cache

# Non-Distributed Cache (Local Cache)

Cache exists inside each application instance memory.

Example:

- Java `HashMap`
    
- Caffeine
    
- Ehcache local mode
    

Architecture:

```text
           ┌──────────────┐
Request →  │ App Instance │
           │   Local RAM  │
           └──────────────┘
```

If you run 3 app instances:

```text
App 1 → own cache
App 2 → own cache
App 3 → own cache
```

Each has separate memory.

---

# Problem with Local Cache

Suppose:

```text
User Profile = "John"
```

App1 caches it.

Then DB updated:

```text
User Profile = "John Cena"
```

App2 updates DB.

But App1 still has old cache:

```text
"John"
```

Now inconsistency occurs.

---

# Distributed Cache

Shared centralized cache.

Example:

- Redis
    
- Hazelcast cluster
    
- Apache Ignite
    

Architecture:

```text
          ┌──────────┐
Request → │ App 1    │
          └────┬─────┘
               │
          ┌────▼─────┐
          │  Redis   │
          └────▲─────┘
               │
          ┌────┴─────┐
          │ App 2    │
          └──────────┘
```

All instances share same cache.

So:

- consistency improves
    
- cache hit ratio improves
    
- memory duplication reduced
    

---

# Is Distributed Cache Scalable?

Yes.

That is one of its biggest advantages.

But scaling introduces:

- partitioning
    
- replication
    
- consistency problems
    

---

# How Distributed Cache Is Scaled

# 1. Vertical Scaling

Increase:

- RAM
    
- CPU
    

Example:

```text
Redis:
4 GB → 64 GB RAM
```

Problem:

- hardware limit exists
    

---

# 2. Horizontal Scaling

Add more cache nodes.

```text
       ┌─────────┐
       │ Redis 1 │
       └────┬────┘
            │
       ┌────▼────┐
       │ Redis 2 │
       └────┬────┘
            │
       ┌────▼────┐
       │ Redis 3 │
       └─────────┘
```

This is real distributed scaling.

---

# How Data Is Distributed?

Using:

# Consistent Hashing

Keys distributed across nodes.

Example:

```text
user:1  → Redis 1
user:2  → Redis 2
user:3  → Redis 3
```

---

# Why Consistent Hashing?

Without it:

Adding a node reshuffles everything.

With consistent hashing:

- minimal key movement
    
- better scalability
    

---

# LRU (Least Recently Used)

Very important cache eviction strategy.

When memory becomes full:

> Remove least recently used entries first.

---

# Example

Cache size = 3

Operations:

```text
PUT A
PUT B
PUT C
```

Cache:

```text
A B C
```

Access A:

```text
GET A
```

Usage order:

```text
B C A
```

Now add D:

```text
PUT D
```

LRU removes:

```text
B
```

Final:

```text
C A D
```

---

# Implementing LRU in Spring Boot

Best option:

- Caffeine
    

---

# Maven

```xml
<dependency>
    <groupId>com.github.ben-manes.caffeine</groupId>
    <artifactId>caffeine</artifactId>
</dependency>
```

---

# Config

```java
@Configuration
@EnableCaching
public class CacheConfig {

    @Bean
    public CacheManager cacheManager() {

        CaffeineCacheManager manager =
                new CaffeineCacheManager();

        manager.setCaffeine(
                Caffeine.newBuilder()
                        .maximumSize(1000)
                        .expireAfterWrite(Duration.ofMinutes(10))
        );

        return manager;
    }
}
```

---

# Where Is LRU Happening?

```java
.maximumSize(1000)
```

When cache exceeds:

- 1000 entries
    

Caffeine automatically evicts:

- least recently used entries
    

Internally:

- uses advanced near-LRU algorithms
    
- optimized for concurrency
    

---

# Manual Cache Invalidation

One of the most important production concepts.

---

# Why Manual Invalidation?

Suppose:

```text
Product price updated
```

Old cached value still exists.

Need to invalidate cache immediately.

---

# Spring Boot Manual Invalidation

# Using `@CacheEvict`

```java
@CacheEvict(
    value = "products",
    key = "#id"
)
public void deleteProduct(Long id) {

    repository.deleteById(id);
}
```

---

# Update Example

```java
@CachePut(
    value = "products",
    key = "#product.id"
)
public Product update(Product product) {

    return repository.save(product);
}
```

---

# Manual Redis Invalidation

Sometimes direct Redis control needed.

```java
@Autowired
private RedisTemplate<String, Object> redisTemplate;

public void invalidate(Long id) {

    redisTemplate.delete("products::" + id);
}
```

---

# Distributed Cache Consistency Problem

MOST IMPORTANT PART.

---

# Problem

Suppose:

```text
App1 updates DB
```

But:

```text
Redis node 2 still has old value
```

Or replicas lag.

This creates stale reads.

---

# Types of Consistency

|Type|Meaning|
|---|---|
|Strong Consistency|all nodes see same data immediately|
|Eventual Consistency|nodes become consistent later|

---

# Reality

Most distributed caches use:

# Eventual Consistency

Because strong consistency is expensive.

---

# Why Strong Consistency Is Hard?

Distributed systems face:

# CAP Theorem

A distributed system can only guarantee 2 of:

```text
C → Consistency
A → Availability
P → Partition Tolerance
```

Network partitions always happen eventually.

So systems usually choose:

```text
AP
```

or

```text
CP
```

---

# Redis Consistency

Redis typically prioritizes:

- availability
    
- performance
    

Replication is asynchronous by default.

Meaning:

- replicas may lag briefly
    

---

# How Consistency Is Achieved

# 1. TTL

Auto expiry.

```text
Cache expires after 5 mins
```

Eventually stale data disappears.

---

# 2. Explicit Invalidation

After DB update:

```text
Delete cache entry
```

Most common production strategy.

---

# 3. Write Through

```text
Write Cache
    ↓
Write DB
```

Both updated together.

Improves consistency.

---

# 4. Write Behind

```text
Write Cache
    ↓
Async DB write later
```

Higher performance.  
Lower consistency.

---

# 5. Event-Driven Invalidation

Very common in microservices.

Architecture:

```text
Product Updated
       ↓
Publish Kafka Event
       ↓
All Services Receive Event
       ↓
Invalidate Local Cache
```

Using:

- Apache Kafka
    
- Redis pub/sub
    

---

# Real Production Multi-Level Cache

Very common architecture.

```text
L1 → Local Caffeine
L2 → Redis
L3 → Database
```

Flow:

```text
Request
  ↓
Caffeine
  ↓ miss
Redis
  ↓ miss
DB
```

---

# Consistency Challenge Here

Suppose:

```text
Redis updated
```

But local Caffeine still stale.

---

# Solution

Use:

- Kafka events
    
- Redis pub/sub
    
- versioning
    
- short TTL
    

---

# Real-Time Example

# E-Commerce Product Service

Suppose:

- 20 app instances
    
- millions of users
    

Without distributed cache:

```text
Each app caches separately
```

Problems:

- duplicate memory
    
- inconsistent data
    
- low cache hit ratio
    

---

With distributed Redis:

```text
All apps share Redis cluster
```

Benefits:

- centralized cache
    
- better hit rate
    
- scalable
    
- consistent invalidation
    

---

# Interview-Ready Answer

> Distributed caching uses a shared cache system like Redis across multiple application instances, while non-distributed caching stores cache locally inside each application instance. Distributed caching improves scalability and consistency but introduces challenges like replication lag and cache invalidation. Scaling is typically achieved using horizontal sharding and consistent hashing. Consistency is maintained using TTL, cache eviction, write-through strategies, and event-driven invalidation mechanisms like Kafka or Redis pub/sub.

---

# Common & Tricky Interview Questions

## Why is distributed cache faster than DB?

Because:

- in-memory
    
- avoids disk IO
    
- avoids expensive queries
    

---

## Why not store everything in Redis?

Because:

- RAM expensive
    
- persistence limitations
    
- stale data risk
    

---

## What is cache stampede?

Many requests simultaneously rebuilding expired cache.

---

## What is cache penetration?

Repeated requests for non-existent keys.

---

## What is cache avalanche?

Many keys expire together causing DB overload.

---

## Why consistent hashing?

Minimizes data reshuffling during scaling.

---

## Why eventual consistency is acceptable?

Because:

- higher availability
    
- better performance
    
- lower latency
    

Most business systems tolerate slight temporary staleness.

# Goal

We’ll build this flow practically:

```text
Product Updated
      ↓
Update DB
      ↓
Publish Kafka Event
      ↓
Other Services Consume Event
      ↓
Invalidate Redis Cache
      ↓
Next Read Rebuilds Cache
```

We will implement:

- Redis distributed cache
    
- Kafka event publishing
    
- Event-driven cache invalidation
    
- TTL
    
- Versioning
    
- Eventual consistency
    

Using:

- Spring Boot
    
- Apache Kafka
    
- Redis
    

---

# Architecture

```text
Client
  ↓
Product Service
  ↓
Redis Cache
  ↓ miss
MySQL

Product Updated
      ↓
Kafka Event Published
      ↓
Inventory Service / Other Instances
      ↓
Invalidate Redis Cache
```

---

# Docker Compose

```yaml
version: '3.8'

services:

  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181

  kafka:
    image: confluentinc/cp-kafka:latest
    depends_on:
      - zookeeper
    ports:
      - "9092:9092"
    environment:
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
      KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR: 1

  redis:
    image: redis
    ports:
      - "6379:6379"
```

Run:

```bash
docker compose up -d
```

---

# Maven Dependencies

```xml
<dependencies>

    <!-- WEB -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <!-- JPA -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-jpa</artifactId>
    </dependency>

    <!-- MYSQL -->
    <dependency>
        <groupId>com.mysql</groupId>
        <artifactId>mysql-connector-j</artifactId>
    </dependency>

    <!-- REDIS -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-data-redis</artifactId>
    </dependency>

    <!-- CACHE -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-cache</artifactId>
    </dependency>

    <!-- KAFKA -->
    <dependency>
        <groupId>org.springframework.kafka</groupId>
        <artifactId>spring-kafka</artifactId>
    </dependency>

</dependencies>
```

---

# application.yml

```yaml
spring:

  datasource:
    url: jdbc:mysql://localhost:3306/products
    username: root
    password: root

  jpa:
    hibernate:
      ddl-auto: update

  data:
    redis:
      host: localhost
      port: 6379

  kafka:
    bootstrap-servers: localhost:9092

    producer:
      key-serializer: org.apache.kafka.common.serialization.StringSerializer
      value-serializer: org.springframework.kafka.support.serializer.JsonSerializer

    consumer:
      group-id: product-group
      auto-offset-reset: earliest
      key-deserializer: org.apache.kafka.common.serialization.StringDeserializer
      value-deserializer: org.springframework.kafka.support.serializer.JsonDeserializer

      properties:
        spring:
          json:
            trusted:
              packages: "*"
```

---

# Enable Cache

```java
@SpringBootApplication
@EnableCaching
public class ProductApplication {
}
```

---

# Product Entity

```java
@Entity
public class Product {

    @Id
    private Long id;

    private String name;

    private double price;

    private Long version;

    // getters setters
}
```

---

# Repository

```java
public interface ProductRepository
        extends JpaRepository<Product, Long> {
}
```

---

# Redis Config With TTL

```java
@Configuration
public class RedisConfig {

    @Bean
    public RedisCacheConfiguration cacheConfiguration() {

        return RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofMinutes(5))
                .disableCachingNullValues();
    }
}
```

---

# Cacheable Read

```java
@Service
@RequiredArgsConstructor
public class ProductService {

    private final ProductRepository repository;

    @Cacheable(
            value = "products",
            key = "#id"
    )
    public Product getProduct(Long id) {

        System.out.println("FETCHING FROM DB");

        sleep();

        return repository.findById(id)
                .orElseThrow();
    }

    private void sleep() {

        try {
            Thread.sleep(3000);
        } catch (Exception e) {
        }
    }
}
```

---

# Event Class

```java
public class ProductUpdatedEvent {

    private Long productId;

    private Long version;

    public ProductUpdatedEvent() {
    }

    public ProductUpdatedEvent(Long productId,
                               Long version) {

        this.productId = productId;
        this.version = version;
    }

    // getters setters
}
```

---

# Kafka Producer

```java
@Service
@RequiredArgsConstructor
public class ProductEventPublisher {

    private final KafkaTemplate<String, Object> kafkaTemplate;

    public void publish(ProductUpdatedEvent event) {

        kafkaTemplate.send(
                "product-updated-topic",
                event
        );
    }
}
```

---

# Product Update API

```java
@RestController
@RequiredArgsConstructor
@RequestMapping("/products")
public class ProductController {

    private final ProductRepository repository;

    private final ProductEventPublisher publisher;

    @PutMapping("/{id}")
    public Product update(
            @PathVariable Long id,
            @RequestBody Product request) {

        Product product =
                repository.findById(id)
                        .orElseThrow();

        product.setName(request.getName());

        product.setPrice(request.getPrice());

        // VERSIONING
        product.setVersion(
                product.getVersion() + 1
        );

        Product saved =
                repository.save(product);

        // PUBLISH EVENT
        publisher.publish(
                new ProductUpdatedEvent(
                        saved.getId(),
                        saved.getVersion()
                )
        );

        return saved;
    }
}
```

---

# Kafka Consumer

This is where:

- eventual consistency
    
- event-driven invalidation  
    happens.
    

```java
@Component
@RequiredArgsConstructor
public class ProductEventConsumer {

    private final RedisTemplate<String, Object>
            redisTemplate;

    @KafkaListener(
            topics = "product-updated-topic",
            groupId = "cache-group"
    )
    public void consume(
            ProductUpdatedEvent event) {

        String cacheKey =
                "products::" + event.getProductId();

        // INVALIDATE CACHE
        redisTemplate.delete(cacheKey);

        System.out.println(
                "CACHE INVALIDATED : " + cacheKey
        );
    }
}
```

---

# Flow Now

# First Request

```http
GET /products/1
```

Output:

```text
FETCHING FROM DB
```

Redis stores:

```text
products::1
```

---

# Second Request

```http
GET /products/1
```

No DB call.

Served from Redis.

---

# Update Product

```http
PUT /products/1
```

Flow:

```text
Update DB
   ↓
Increment Version
   ↓
Publish Kafka Event
   ↓
Consumer Receives Event
   ↓
Delete Redis Cache
```

---

# Next GET Request

Since cache deleted:

```text
Redis MISS
    ↓
Fetch DB
    ↓
Store Fresh Cache
```

This is:

# Eventual Consistency

Because:

- cache becomes correct shortly after event processing
    

---

# Why Versioning?

Suppose:

```text
Event version = 2
```

But old delayed event arrives:

```text
version = 1
```

Without versioning:

- stale overwrite possible
    

---

# Version Check Example

```java
@KafkaListener(
        topics = "product-updated-topic"
)
public void consume(
        ProductUpdatedEvent event) {

    String versionKey =
            "product-version::"
                    + event.getProductId();

    Object existingVersion =
            redisTemplate.opsForValue()
                    .get(versionKey);

    Long currentVersion =
            existingVersion == null
                    ? 0
                    : Long.valueOf(
                    existingVersion.toString());

    // IGNORE OLD EVENTS
    if(event.getVersion() < currentVersion) {

        System.out.println(
                "OLD EVENT IGNORED"
        );

        return;
    }

    redisTemplate.delete(
            "products::"
                    + event.getProductId());

    redisTemplate.opsForValue().set(
            versionKey,
            event.getVersion()
    );
}
```

---

# Redis TTL

Already configured:

```java
.entryTtl(Duration.ofMinutes(5))
```

Meaning:

```text
Cache auto expires after 5 mins
```

Even if invalidation fails:

- stale cache eventually disappears
    

---

# Multi-Instance Scenario

Suppose:

```text
App Instance 1
App Instance 2
App Instance 3
```

All consume Kafka events.

So:

```text
All invalidate cache simultaneously
```

This is distributed invalidation.

---

# Real Production Improvement

Usually:

- local cache + redis
    

```text
L1 → Caffeine
L2 → Redis
L3 → DB
```

Then Kafka invalidates:

- all local caches
    
- redis cache
    

---

# Production-Grade Pattern

Real companies often use:

# Cache Aside Pattern

Flow:

```text
READ:
    Cache
      ↓ miss
    DB
      ↓
    Cache

WRITE:
    DB
      ↓
    Publish Event
      ↓
    Invalidate Cache
```

This is the most common architecture.

---

# Interview-Ready Answer

> In Spring Boot distributed caching, eventual consistency is commonly achieved using event-driven cache invalidation. After updating the database, the service publishes a Kafka event. Consumers receive the event and invalidate Redis cache entries. TTL provides backup expiration, while versioning prevents stale events from overwriting newer state. This pattern is widely used in scalable microservice architectures.