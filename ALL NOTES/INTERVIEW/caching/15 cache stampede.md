---
notion_page_id: 3f5db6aa-17a8-813f-a43f-ca37baafe6b9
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

When cache expires:

Only one request is allowed to rebuild cache.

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