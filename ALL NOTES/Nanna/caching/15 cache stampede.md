---
notion_page_id: 3f5db6aa-17a8-8165-8c2f-e68f3890fb80
---
# Cache Stampede (Cache Breakdown)

Now we're entering the area where caching becomes a **system design topic**, not just a Spring annotation topic.

---

# The Problem

Suppose you have:

```java
@Cacheable("customerProfile")
public Customer getCustomer(Long customerId) {
    return repository.findById(customerId).get();
}
```

Customer:

```text
101
```

is extremely popular.

Maybe it's a corporate customer whose profile is viewed thousands of times.

---

Cache contains:

```text
customerProfile::101
```

TTL:

```text
10 Minutes
```

---

For 10 minutes:

```text
User Requests
      ↓
Redis
      ↓
Cache Hit
      ↓
Return Data
```

Database is relaxed.

Everything looks perfect.

---

# The Disaster

At exactly:

```text
10:10:00
```

TTL expires.

Redis removes:

```text
customerProfile::101
```

---

Now imagine:

```text
50,000 users
```

request the same customer profile at the same time.

---

Request 1:

```text
Cache Miss
```

---

Request 2:

```text
Cache Miss
```

---

Request 3:

```text
Cache Miss
```

---

Request 50,000:

```text
Cache Miss
```

---

All requests go to database.

```text
                DB
              / | \
             /  |  \
            /   |   \
      50,000 Requests
```

Database suddenly gets hammered.

---

# What Happens Next?

Database CPU:

```text
100%
```

Connection pool:

```text
Exhausted
```

Threads:

```text
Blocked
```

Response times:

```text
20ms → 5 seconds
```

Possibly:

```text
Database Crash
```

This situation is called:

```text
Cache Stampede
```

or

```text
Cache Breakdown
```

---

# Why Does It Happen?

Because:

```text
One Popular Cache Entry
            +
TTL Expired
            +
Huge Traffic
            =
Cache Stampede
```

---

# Visual Understanding

Normal situation:

```text
Users
  |
  |
Redis
  |
  |
Database
```

99% requests stop at Redis.

---

After expiry:

```text
Users
  |
  |
Redis (MISS)
  |
  |
Database
```

Every request reaches database.

---

# Banking Example

Suppose:

```text
Current Interest Rate
```

is cached.

Millions of customers check it.

---

Cache key:

```text
interestRate
```

TTL:

```text
1 hour
```

---

At:

```text
11:00 AM
```

Cache expires.

---

Suddenly:

```text
100,000 requests
```

arrive.

All miss.

All hit database.

---

Database becomes overloaded.

---

# Solution 1: Cache Rebuilding Lock

This is the most common solution.
When cache expires: Only one request is allowed to rebuild cache.

---
Example:
Request A:
```text
Cache Miss
```
Acquires lock.
```text
LOCK ACQUIRED
```

Goes to database.

---

Requests B, C, D, E...

```text
Cache Miss
```

See lock already exists.

Instead of hitting DB:

```text
Wait
```

---

Request A:

```text
DB Query
```

gets data.

Stores in Redis.

Releases lock.

---

Now:

```text
Requests B,C,D,E
```

read fresh cache.

Only one DB call happened.

---

Visualization:

```text
Request A
    |
    v
 Database
    |
    v
 Redis

Request B
Request C
Request D
    |
    v
 Wait
```



# Handling Cache Stampede with `RedisTemplate` + Locking

Yes. **Absolutely.** In fact, manual locking via `RedisTemplate` is the **most explicit way** to prevent cache stampede. Let me show you the full pattern.

---



- All 1000 see a cache MISS
- All 1000 rush to the database / external API
- Database gets hammered
- Response times explode
- Possibly a full outage

This is called **cache stampede** (also "thundering herd" or "dog-pile effect").

```mermaid
flowchart TB
    Expire["Cache key expires 💥"] --> R1[Request 1]
    Expire --> R2[Request 2]
    Expire --> R3[Request 3]
    Expire --> R4["... Request 1000"]
    R1 --> DB[(Database)]
    R2 --> DB
    R3 --> DB
    R4 --> DB
    DB --> Overload["🔥 Database overloaded"]

    style Expire fill:#ffe6e6,stroke:#cc0000
    style Overload fill:#ffcccc,stroke:#cc0000
```

---

## 🎯 The Fix: Only ONE Caller Rebuilds

The idea:

1. Cache miss → **try to acquire a lock**
2. **Only the lock holder** calls the DB / API
3. Everyone else **waits and retries** the cache
4. Lock holder stores the fresh value and releases the lock
5. Waiting requests find the fresh value in cache → return

```
Cache MISS
    │
    ├── Try lock
    │      │
    │      ├── Got lock? YES → load from DB → store → release lock → return
    │      └── Got lock? NO  → wait → retry cache → return
```

---

## 🎬 Mermaid Diagram — The Lock Pattern

```mermaid
flowchart TB
    Start["getCustomer(101)"] --> Cache

    Cache{"Check cache<br/>key = customer:101"} -->|HIT| Return1["✅ Return cached value"]

    Cache -->|MISS| TryLock{"Try lock<br/>SET lock:101 NX EX 10"}

    TryLock -->|"acquired ✅"| Load["⚙️ Load from DB"]
    Load --> Store["💾 SET customer:101 = value EX 300"]
    Store --> Release["🔓 DEL lock:101"]
    Release --> Return2["✅ Return fresh value"]

    TryLock -->|"not acquired ❌"| Wait["⏳ Wait 50-100 ms"]
    Wait --> Retry{"Retry cache<br/>(a few times)"}

    Retry -->|HIT| Return3["✅ Return cached value"]
    Retry -->|"still MISS<br/>after retries"| LoadFallback["⚠️ Fallback: load from DB anyway<br/>(or return stale / error)"]

    style TryLock fill:#800000,color:#fff
    style Load fill:#e6ffe6,stroke:#00aa00
    style Store fill:#e6ffe6,stroke:#00aa00
    style Release fill:#e6ffe6,stroke:#00aa00
    style Wait fill:#fff4cc,stroke:#cc9900
```

---

## 💻 The Code — Step by Step

### 1. Setup

```java
@Autowired
private RedisTemplate<String, Object> redisTemplate;

@Autowired
private CustomerRepository repository;
```

### 2. The Core Pattern

```java
public Customer getCustomer(Long id) {
    String cacheKey = "customer:" + id;
    String lockKey  = "lock:customer:" + id;
    Duration cacheTtl = Duration.ofMinutes(5);
    Duration lockTtl  = Duration.ofSeconds(10);

    // 1. Try cache first (fast path)
    Customer cached = (Customer) redisTemplate.opsForValue().get(cacheKey);
    if (cached != null) return cached;

    // 2. Cache MISS → try to acquire the lock
    Boolean gotLock = redisTemplate.opsForValue()
        .setIfAbsent(lockKey, "1", lockTtl);

    if (Boolean.TRUE.equals(gotLock)) {
        // 3. This thread is the "winner" → load from DB
        try {
            Customer fresh = repository.findById(id).orElseThrow();

            redisTemplate.opsForValue()
                .set(cacheKey, fresh, cacheTtl);

            return fresh;
        } finally {
            redisTemplate.delete(lockKey);   // always release
        }
    } else {
        // 4. Another thread holds the lock → wait and retry cache
        return waitForCacheOrFallback(cacheKey, id, lockKey);
    }
}
```

## What does `setIfAbsent()` do?
It means:
> **Set this Redis key only if it does not already exist.**
Think of it like:
```text
IF "lock:customer:101" does NOT exist
    CREATE it
    return TRUE
ELSE
    DON'T create it
    return FALSE
```
### First thread
Initially Redis has no lock:
```
Redis
(no lock:customer:101)
```
Thread 1 executes:
```
setIfAbsent("lock:customer:101", "1", 30 seconds);
```
Redis creates:
```
lock:customer:101 → 1
```
and returns:
```
true
```
Therefore:
```
gotLock == true
```
Thread 1 has **acquired the lock**.
### Second thread

Now Thread 2 comes along:
```
setIfAbsent("lock:customer:101", "1", 30 seconds);
```
But the key already exists:
```
lock:customer:101 → 1
```
So Redis **doesn't overwrite it**.
It returns:
```
false
```
Therefore:
```
gotLock == false
```
Thread 2 **did not acquire the lock**.

## 🔬 Why `setIfAbsent` Is the Right Tool

```java
redisTemplate.opsForValue().setIfAbsent(lockKey, "1", lockTtl);
```

This maps to raw Redis:
```
SET lock:customer:101 1 NX EX 10
```

| Part | Meaning |
|---|---|
| `SET` | Set the key |
| `NX` | **Only if it does Not eXist** (atomic check-and-set) |
| `EX 10` | Auto-expire in 10 seconds |

**Why it matters:** `NX` is **atomic** inside Redis. If 1000 threads call it simultaneously, **exactly one** gets `true`. The rest get `false`. No race conditions. No distributed lock library needed for the simple case.

---
`synchronized` and Java's `Lock` API work **only inside one JVM**, while Redis locks can coordinate **multiple application instances**.


## ⚠️ The Critical Details (Don't Skip These)

### 1. **Always set a TTL on the lock**

```java
Duration lockTtl = Duration.ofSeconds(10);   // ✅ ALWAYS
```

If the lock holder **crashes** before deleting the lock, without a TTL the lock would live forever → deadlock. The TTL guarantees auto-release.

### 2. **Release in `finally`**

```java
try {
    // load + store
} finally {
    redisTemplate.delete(lockKey);    // ✅ even if exception
}
```

### 3. **Lock TTL > expected load time**

If loading takes 3s on average but the lock TTL is 2s, the lock expires mid-load, and a second thread starts loading too. **Rule:** lock TTL ≈ 2× your p99 load time.

### 4. **Don't over-retry**

10 retries × 100 ms = 1 second max wait. Beyond that, fall back to DB. Otherwise you'll pile up threads.

---


---



---

## 📊 Before vs After

| Scenario | Without lock | With lock |
|---|---|---|
| 1000 concurrent misses | 1000 DB calls | **1 DB call** |
| DB load during expiry | Massive spike | Flat |
| Response time | Spikes to seconds | One slow, rest fast |
| Risk of outage | High | Low |

---

## 🎯 Summary — The Pattern

```mermaid
flowchart LR
    M["Cache MISS"] --> L{"Acquire lock<br/>SET NX EX"}
    L -->|"YES"| W["Load from DB<br/>Store in cache<br/>Release lock"]
    L -->|"NO"| Wait["Wait + retry cache"]
    Wait -->|"HIT"| Done["✅ Return"]
    W --> Done
    Wait -->|"Timeout"| Fallback["Load from DB<br/>(fallback)"]

    style L fill:#800000,color:#fff
    style W fill:#e6ffe6,stroke:#00aa00
```

---

## 📌 One-Line Takeaway

> **To prevent cache stampede: use `redisTemplate.opsForValue().setIfAbsent(key, token, ttl)` as a distributed lock. Only the lock holder rebuilds the cache. Everyone else waits and re-reads the cache.**

---

## 🛠️ Alternatives You Should Know

| Approach | How it works | Trade-off |
|---|---|---|
| **Distributed lock** (this pattern) | One caller rebuilds | Extra Redis round-trips |
| **Probabilistic early expiration** (XFetch) | Refresh *before* expiry | No lock needed, harder to tune |
| **Background refresh** | `@Scheduled` job refreshes before TTL | Best for known-hot keys |
| **Stale-while-revalidate** | Serve stale + refresh async | Requires stale data tolerance |
| **Redisson's `RLock`** | Library version of this pattern | Easier API, extra dependency |

---

 **Redisson-based version** (much less code, same result) or the **XFetch / early-recompute** pattern (no lock, purely probabilistic)? Both are production-grade alternatives to the manual lock you just saw.







example code
```java
import org.redisson.api.RLock;
import org.redisson.api.RedissonClient;
import org.redisson.api.Redisson;
import org.redisson.config.Config;

public class LoanEligibilityCache {
    private final RedissonClient redisson;
    private final String CACHE_KEY = "loan:eligibility:customer:";
    private final String LOCK_KEY = "loan:eligibility:lock:";

    public LoanEligibilityCache() {
        Config config = new Config();
        config.useSingleServer().setAddress("redis://127.0.0.1:6379");
        this.redisson = Redisson.create(config);
    }

    public String getEligibility(String customerId) {
        String key = CACHE_KEY + customerId;
        String cached = getFromCache(key);
        if (cached != null) {
            return cached;
        }

        RLock lock = redisson.getLock(LOCK_KEY + customerId);
        boolean acquired = false;
        try {
            acquired = lock.tryLock(0, 10, java.util.concurrent.TimeUnit.SECONDS);
            if (acquired) {
                // Double-check inside lock
                cached = getFromCache(key);
                if (cached == null) {
                    cached = rebuildFromCoreBanking(customerId);
                    putInCache(key, cached, 300); // TTL 5 minutes
                }
            } else {
                // Another thread/server is rebuilding → serve fallback
                cached = getStaleOrFallback(customerId);
            }
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            if (acquired) {
                lock.unlock();
            }
        }
        return cached;
    }

    private String getFromCache(String key) {
        // Redis GET
        return null; // implement
    }

    private void putInCache(String key, String value, int ttlSeconds) {
        // Redis SETEX
    }

    private String rebuildFromCoreBanking(String customerId) {
        // Expensive DB/API call to core banking system
        return "Eligibility@" + customerId + "@" + System.currentTimeMillis();
    }

    private String getStaleOrFallback(String customerId) {
        return "StaleEligibility@" + customerId;
    }
}

```
---

# Solution 2: Never Let Hot Data Expire

Some data is extremely popular.

Example:

```text
Interest Rates
Branch Information
Country Codes
```

Instead of:

```text
TTL = 10 minutes
```

use:

```text
Very Long TTL
```

or

```text
No Expiry
```

and refresh manually.

---

Banking example:

```text
Interest Rate Cache
```

updated when RBI changes rates.

Not every 10 minutes.

---

# Solution 3: Background Refresh

Instead of waiting for users.

Refresh cache before expiry.

---

Timeline:

```text
10:00 Cache Created
10:09 Refresh Triggered
10:10 Old Cache Expires
```

New cache already exists.

Users never see cache miss.

---

This is called:

```text
Cache Warming
```

or

```text
Refresh Ahead
```

---

# Solution 4: Randomized TTL

This is very common.

Suppose you cache:

```text
Customer 1
Customer 2
Customer 3
...
Customer 1,000,000
```

All have:

```text
TTL = 1 hour
```

---

Problem:

Exactly after 1 hour:

```text
1 Million Entries Expire
```

Massive traffic hits DB.

---

Instead:

```text
TTL = 1 hour + random(0-10 minutes)
```

Examples:

```text
Customer 1 → 61 min
Customer 2 → 64 min
Customer 3 → 68 min
Customer 4 → 70 min
```

Now expirations are spread out.

Database load remains smooth.

---

# Redis Lock Example (Concept)

```text
Cache Miss
     |
     v
Acquire Lock
     |
     +---- Failed ?
              |
             Yes
              |
             Wait
              |
             Retry Cache
```

---

If lock succeeds:

```text
Acquire Lock
      |
      v
Database Query
      |
      v
Store In Redis
      |
      v
Release Lock
```

---

# Real Production Example

Imagine:

```text
Amazon Product
iPhone
```

Millions of users view it.

---

Cache expires.

Without protection:

```text
Millions of DB Queries
```

---

With lock:

```text
1 DB Query
```

then:

```text
Millions of Redis Hits
```

Huge difference.

---

# Spring Perspective

Spring's:

```java
@Cacheable
```

does not automatically solve cache stampede.

It only provides:

```text
Cache Lookup
Cache Storage
```

Stampede prevention requires:

```text
Redis Locks
Distributed Locks
Refresh Ahead
Custom Logic
```

---

# Interview Question

### What is Cache Stampede?

A cache stampede occurs when a popular cache entry expires and a large number of requests simultaneously experience a cache miss. All requests then hit the database at the same time, causing excessive load, increased latency, and potentially database failure.

---

# Interview Question

### How do you prevent Cache Stampede?

Common approaches:

1. Distributed locking (Redis lock)
    
2. Cache warming / refresh ahead
    
3. Long TTL for hot data
    
4. Randomized TTL values
    
5. Background cache refresh
    

---

# Real Banking Interview Answer

Suppose loan interest rates are cached in Redis with a TTL of one hour. If the cache expires and thousands of customers request the rate simultaneously, all requests may hit the database, causing a cache stampede. To prevent this, we can use a distributed lock so only one request reloads the data while other requests wait and then read the refreshed cache.

---

Now comes another famous interview topic that is often asked immediately after stampede:

# Cache Aside Pattern

This is the caching pattern Spring's `@Cacheable` is secretly implementing behind the scenes. Understanding it helps explain **why caching works the way it does in enterprise applications**.