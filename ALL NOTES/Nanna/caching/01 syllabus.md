---
notion_page_id: 3f5db6aa-17a8-81f2-9868-eecab8c7a411
---

# Complete Spring Boot Caching Mastery Roadmap

Excellent goal, Nanna.

Caching is one of those topics where many developers know `@Cacheable`, but very few understand:
- When to cache
- When NOT to cache
- Cache consistency problems
- Distributed caching
- Banking-grade cache design
- Cache stampede
- Cache eviction strategies
- Redis clustering
- Multi-level caching
- Event-driven cache invalidation
- Cache observability

Those are exactly the things senior engineers and architects are asked in interviews.

---

### Case Study Architecture: ABC Bank
We will use a **Banking Application** throughout. Imagine we are building **ABC Bank** with the following microservices:
- [[Customer Service]]
- [[Account Service]]
- Transaction Service
- Loan Service
- Credit Card Service
- Notification Service

We will learn every caching concept using these modules.

---

## PHASE 1 — Caching Fundamentals

### Module 1: What is Caching?
**Topics Covered:**
- What is cache?
- Why cache exists?
- Memory vs Database
- Latency comparison
- Read-through thinking
- Banking examples

> [!yellow] ❓
> **Interview Questions**
> - What is caching?
> - Why use caching?
> - Benefits and drawbacks?

---

### Module 2: When Should We Cache?
**Topics Covered:**
- **Good candidates:**
  - Customer Profile
  - Branch Details
  - Currency Rates
  - Product Catalog
- **Bad candidates:**
  - Account Balance
  - Transaction Ledger
  - OTP

**Banking Case Study:**
- Should we cache account balance? *(Answer is usually NO)*

> [!yellow] ❓
> **Interview Questions**
> - What data should be cached?
> - What data should never be cached?

---

### Module 3: Cache Patterns
**Topics & Common Strategies:**

#### 1. Cache Aside Pattern
*Application controls cache. Most common pattern.*

```mermaid
flowchart LR
    App["Application"] --> Cache["Cache"]
    Cache -->|"Cache Miss"| DB[(Database)]
    DB --> Cache
```

#### 2. Read Through Cache
*Cache loads data itself.*

#### 3. Write Through Cache
*Database and Cache are updated together.*

#### 4. Write Behind Cache
*Cache first, Database later. Risky in banking.*

#### 5. Refresh Ahead Cache
*Cache updates before expiry.*

> [!green] 💡
> **Interview Favorite**
> **Explain Cache Aside vs Write Through.**

---

## PHASE 2 — Spring Boot Cache Basics

### Module 4: Spring Cache Abstraction
**Topics Covered:**
- `@EnableCaching`
- `CacheManager`
- Cache abstraction

**Architecture:**
```mermaid
flowchart TD
    Controller["Controller"] --> Service["Service"]
    Service --> Cacheable["@Cacheable"]
    Cacheable --> CacheManager["CacheManager"]
```

---

### Module 5: @Cacheable
**Topics Covered:**
```java
@Cacheable("customers")
```
- How it works internally
- Proxy mechanism
- AOP involvement
- Self-invocation problem

**Bank Example:**
```java
getCustomerById()
```

> [!yellow] ❓
> **Interview Questions**
> - How does `@Cacheable` work internally?
> - Why doesn't it work inside same class?

---

### Module 6: Cache Keys
**Topics Covered:**
- Default key generation
- Custom keys:
  ```java
  @Cacheable(
      value = "customer",
      key = "#customerId"
  )
  ```
- SpEL (Spring Expression Language)
- Composite keys:
  ```java
  key = "#branchId + '_' + #customerId"
  ```

---

### Module 7: @CachePut
**Topics Covered:**
- Why it exists
- Difference from `@Cacheable`

**Bank Example:**
```java
updateCustomer()
```

> [!yellow] ❓
> **Interview Question**
> **CachePut vs Cacheable**

---

### Module 8: @CacheEvict
**Topics Covered:**
- Removing stale data using `@CacheEvict`
- Single key eviction
- All entries eviction:
  ```java
  allEntries = true
  ```

**Bank Example:**
- Customer address update

---

### Module 9: @Caching
**Topics Covered:**
- Combining multiple caching operations:
  ```java
  @Caching(
      put = {},
      evict = {}
  )
  ```

---

## PHASE 3 — Redis Fundamentals

### Module 10: Why Redis?
**Topics Covered:**
- Why not `HashMap`?
- Why Redis?
- In-memory architecture
- Persistence
- Replication

> [!yellow] ❓
> **Interview Question**
> **Why Redis over database?**

---

### Module 11: Redis Data Structures
**Topics Covered:**
- String
- Hash
- List
- Set
- Sorted Set

**Bank Examples:**
- Customer Cache → Hash
- Leaderboard → Sorted Set

---

### Module 12: Spring Boot + Redis
**Topics Covered:**
- Configuration:
  ```yaml
  spring:
    cache:
      type: redis
  ```
- Connection setup
- Serialization

---

### Module 13: TTL (Time To Live)
**Topics Covered:**
- Time To Live:
  ```java
  Duration.ofMinutes(10)
  ```

**Bank Example:**
- Exchange Rates

> [!yellow] ❓
> **Interview Question**
> **Why TTL is important?**

---

## PHASE 4 — Advanced Caching

### Module 14: Cache Consistency
*The biggest challenge in distributed systems.*

**Topics Covered:**
- DB updated, Cache stale — Now what?
- Strategies:
  - Evict
  - Update
  - Refresh

**Bank Example:**
- Customer changed address

---

### Module 15: Cache Stampede
**Topics Covered:**
- 1000 users arrive, cache expires simultaneously, all hit DB, DB dies.
- **Solutions:**
  - Locking / Mutex
  - Refresh Ahead

> [!green] 💡
> **Interview Favorite**
> **How to prevent cache stampede under high concurrency?**

---

### Module 16: Cache Penetration
**Topics Covered:**
- Repeated requests for invalid IDs (e.g. `customerId = 99999999` not in DB, not in cache, DB hammered).
- **Solutions:**
  - Null caching
  - Bloom filters

---

### Module 17: Cache Avalanche
**Topics Covered:**
- Millions of keys expire together causing DB explosion.
- **Solutions:**
  - Random TTL
  - Staggered expiration

---

### Module 18: Cache Hot Keys
**Topics Covered:**
- Celebrity account / extreme traffic key: everyone accesses it, single Redis node overloaded.
- **Solutions:**
  - Replication
  - Local cache

---

## PHASE 5 — Enterprise Banking Design

### Module 19: Multi-Level Cache
**Architecture:**
```mermaid
flowchart LR
    App["Application"] --> L1["L1: Caffeine (Local In-Memory)"]
    L1 -->|"Miss"| L2["L2: Redis (Distributed)"]
    L2 -->|"Miss"| L3[(L3: Database)]
```

**Bank Example:**
- Customer profile lookup

---

### Module 20: Distributed Caching
Multiple microservices sharing Redis:
```mermaid
flowchart TD
    AS["Account Service"] --> Redis[(Shared Redis Cache)]
    LS["Loan Service"] --> Redis
    CS["Customer Service"] --> Redis
```

---

### Module 21: Event-Driven Cache Invalidation
Enterprise standard using Kafka:
```mermaid
flowchart TD
    Customer["Customer Updated"] --> Kafka["Kafka Event"]
    Kafka --> Evict["All Services Evict Cache"]
```

---

### Module 22: CQRS + Cache
- Read-optimized architecture used extensively in fintech.

---

### Module 23: Cache Warming
- Startup preload:
  - Bank branches
  - Currency rates

---

## PHASE 6 — Production Grade Redis

### Module 24: Redis Replication
- Master, Replica, and Failover

---

### Module 25: Redis Sentinel
- High availability monitoring and automated failover

---

### Module 26: Redis Cluster
- Sharding and horizontal scaling

---

### Module 27: Redis Persistence
- RDB, AOF, and Hybrid persistence

> [!green] 💡
> **Interview Favorite**
> **Redis RDB vs AOF persistence trade-offs.**

---

## PHASE 7 — Observability

### Module 28: Metrics
**Topics Covered:**
- Cache Hit Ratio
- Cache Miss Ratio
- Eviction Count
- Latency

**Tools:**
- Micrometer
- Prometheus
- Grafana

---

### Module 29: Monitoring
**Detect:**
- Hot Keys
- Stampedes
- Memory Leaks

---

## PHASE 8 — Banking Architecture Case Study

### Module 30: Design Caching For A Bank
We will design:
- **Customer Service:** What to cache?
- **Account Service:** What NOT to cache?
- **Loan Service:** TTL strategy?
- **Transaction Service:** Eviction strategy?
- **Branch Service:** Refresh strategy?

> [!blue] 📝
> **Architecture Expectation**
> This is the level expected from a Senior Engineer or Solution Architect.

---

## Interview Mastery Section
By the end, you should be able to answer:
- [x] What is caching?
- [x] Cache Aside vs Write Through?
- [x] Cacheable vs CachePut vs CacheEvict?
- [x] Why Redis?
- [x] Why not cache account balance?
- [x] Cache Stampede?
- [x] Cache Penetration?
- [x] Cache Avalanche?
- [x] Multi-level caching?
- [x] Distributed caching?
- [x] Redis Cluster?
- [x] Redis Sentinel?
- [x] Event-driven cache invalidation?
- [x] Design caching for a banking application?

---

## Learning Order
We'll proceed in this exact order:
1. What is Caching?
2. Why Caching?
3. Banking Use Cases
4. What Should Be Cached?
5. What Should Never Be Cached?
6. Cache Aside Pattern
7. Spring Cache Abstraction
8. `@Cacheable`
9. `@CachePut`
10. `@CacheEvict`
11. Redis
12. Advanced Topics
13. Enterprise Banking Design

---

### Lesson 1 (Next)
**"What is Caching, Why Does It Exist, and Why Databases Alone Are Not Enough?"**

In that lesson I'll cover:
- Theory
- Mermaid architecture diagrams
- Banking examples
- Real production scenario
- Interview answer
- Common mistakes
- Tricky interview questions

This will build the foundation for everything that follows.
