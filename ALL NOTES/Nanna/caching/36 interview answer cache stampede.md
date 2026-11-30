---
notion_page_id: 3f5db6aa-17a8-81c7-b6a8-e57559ac6f8d
---
## Interview Answer: How do you prevent Cache Stampede?

**Cache stampede**, also called **cache thundering herd**, happens when a popular cache entry expires and many requests arrive at almost the same time.

Without protection:

```text
100 requests
     ↓
Cache MISS
     ↓
100 requests query DB
     ↓
DB overloaded
```

### 1. `sync = true`

In Spring Cache, we can use:

```java
@Cacheable(
    value = "customers",
    key = "#customerId",
    sync = true
)
public Customer getCustomer(Long customerId) {
    return customerRepository.findById(customerId)
            .orElseThrow();
}
```

`sync = true` tells the cache abstraction to **coordinate concurrent cache misses for the same key**, so one thread loads the value while the others wait and then use the populated cache entry.

```text
Request 1 ──┐
Request 2 ──┤
Request 3 ──┼──→ Cache MISS
Request 4 ──┤
Request 5 ──┘
              ↓
       One thread loads DB
              ↓
         Store in Cache
              ↓
       Other threads get
        cached result
```

**Important limitation:** `sync = true` is intended for coordination within the **cache manager/cache implementation**, and it does not give you a distributed lock across independent JVM instances.

So if you have:

```text
JVM 1                  JVM 2
  ↓                      ↓
Request                 Request
  ↓                      ↓
Cache MISS              Cache MISS
  ↓                      ↓
DB call                 DB call
```

`sync = true` on JVM 1 does not automatically coordinate with JVM 2.

---

## 2. Distributed Lock — Redis/Redisson

For multiple application instances, use a **distributed lock**, commonly backed by Redis.

For example, with Redisson:

```text
JVM 1 ──────┐
JVM 2 ──────┤
JVM 3 ──────┼──→ Cache MISS
JVM 4 ──────┘
             ↓
        Redis Lock
             ↓
     ┌───────┴───────┐
     │               │
   Lock          Others wait
   acquired
     ↓
  Fetch DB
     ↓
  Put Redis
     ↓
 Release Lock
     ↓
 Others read
 cached value
```

The important point is that **Redis provides coordination shared by all JVMs**.

---

## 3. Randomized TTL

Another technique is to avoid having thousands of popular keys expire at exactly the same time.

Instead of:

```text
TTL = 2 hours
```

use something like:

```text
TTL = 2 hours + random(0–10 minutes)
```

For example:

```text
Customer A → 2h 03m
Customer B → 2h 08m
Customer C → 2h 01m
Customer D → 2h 09m
```

Therefore, expirations are spread over time:

```text
Without randomized TTL:

10:00 ──── 10,000 keys expire
              ↓
          Huge DB load


With randomized TTL:

10:00 ── 500 expire
10:02 ── 700 expire
10:04 ── 400 expire
10:07 ── 800 expire
10:09 ── 600 expire
              ↓
       Load is distributed
```

Randomized TTL **reduces the probability of a synchronized expiration**, but it does not completely eliminate stampede.

---

# ⭐ Strong interview answer

If the interviewer asks:

> **"How would you handle cache stampede in a distributed Spring Boot application?"**

You can answer:

> **"Cache stampede occurs when a popular cache entry expires and many concurrent requests simultaneously miss the cache and hit the database.**
> 
> **For a single JVM, Spring Cache's `sync = true` can coordinate concurrent loads for the same key, so only one thread performs the underlying load while others wait for the cached result.**
> 
> **However, `sync = true` does not provide distributed coordination across multiple independent JVMs. In a distributed deployment, I would use a distributed lock, for example a Redis-based lock using Redisson, so that only one application instance refreshes the missing key.**
> 
> **I would also consider randomized TTLs to prevent many keys from expiring simultaneously. For very hot data, another option is proactive refresh or stale-while-revalidate."**

### Remember this interview shortcut

```text
Cache Stampede
      │
      ├── Single JVM
      │      ↓
      │   sync = true
      │
      ├── Multiple JVMs
      │      ↓
      │   Redis Distributed Lock
      │      ↓
      │   Redisson
      │
      └── Avoid synchronized expiration
             ↓
        Randomized TTL
```

**One-line distinction:**

> `sync = true` → **local concurrency coordination**  
> Redis/Redisson lock → **distributed coordination**  
> Randomized TTL → **reduces synchronized expiration**