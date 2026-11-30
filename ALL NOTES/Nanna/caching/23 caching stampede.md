---
notion_page_id: 3f5db6aa-17a8-81de-a841-df92acd6d3b0
---
Excellent question, Nav — handling the **cache stampede problem** is critical in banking/insurance systems where thousands of requests can hit the same cache key at once (e.g., premium calculation or loan eligibility). Let’s break it down.

---

## 🔥 What is a Cache Stampede?

- Happens when a **popular cache entry expires** and many clients simultaneously request it.
- All requests miss the cache → they all hit DB/API → massive load spike.
- Typical in **high‑traffic systems** (e.g., insurance premium quotes at midnight renewal, loan eligibility checks during campaigns).

# Read‑Through cache pattern
**The Read‑Through cache pattern means your application always talks to the cache first; if the data isn’t there, the cache itself fetches it from the database, stores it, and then returns it. This simplifies application code and ensures frequently accessed data is served quickly with reduced database load.**

## 🛠️ Industry Strategies to Handle Stampede

### **1. Request Coalescing (Single Flight)**

- Only **one thread** recomputes the value. Others wait.
- Example: Use a `ConcurrentMap` or `Semaphore` to ensure only one recomputation.

```java
@Service
@RequiredArgsConstructor
public class ProductServiceRedisLock {

    private final ProductRepository repository;
    private final CacheManager cacheManager;
    private final RedissonClient redissonClient;   // Add Redisson dependency

    public Product getProduct(Long id) {
        Cache cache = cacheManager.getCache("products");
        Product product = cache != null ? cache.get(id, Product.class) : null;

        if (product != null) {
            return product;
        }

        String lockKey = "lock:product:" + id;
        RLock lock = redissonClient.getLock(lockKey);

        try {
            // Try lock with timeout
            boolean acquired = lock.tryLock(5, 10, TimeUnit.SECONDS);
            if (!acquired) {
                // Someone else is loading it, wait and read from cache
                Thread.sleep(100);
                return cache != null ? cache.get(id, Product.class) : loadFromDb(id);
            }

            // Double check after acquiring lock
            product = cache != null ? cache.get(id, Product.class) : null;
            if (product != null) {
                return product;
            }

            product = loadFromDb(id);

            if (cache != null) {
                cache.put(id, product);
            }
            return product;

        } catch (Exception e) {
            throw new RuntimeException("Failed to load product", e);
        } finally {
            if (lock.isHeldByCurrentThread()) {
                lock.unlock();
            }
        }
    }

    private Product loadFromDb(Long id) {
        System.out.println("Loading from DB: " + id);
        try {
            Thread.sleep(600); // Simulate load
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
        return repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Not found"));
    }
}
```



```java
private final ConcurrentHashMap<String, Object> locks = new ConcurrentHashMap<>();

public LoanEligibilityResult checkEligibility(Long customerId, String loanType) {
    String cacheKey = customerId + "_" + loanType;
    LoanEligibilityResult cached = redisTemplate.opsForValue().get(cacheKey);
    if (cached != null) return cached;

    Object lock = locks.computeIfAbsent(cacheKey, k -> new Object());
    synchronized (lock) {
        cached = redisTemplate.opsForValue().get(cacheKey);
        if (cached != null) return cached;

        LoanEligibilityResult result = computeEligibility(customerId, loanType);
        redisTemplate.opsForValue().set(cacheKey, result, Duration.ofHours(2));
        locks.remove(cacheKey);
        return result;
    }
}
```

---

### **2. Early Re‑Caching (Soft Expiry)**

- Store two TTLs:
    - **Hard TTL** → when data is invalid.
    - **Soft TTL** → when data is “stale but usable.”
- If soft TTL passes, return stale data and refresh asynchronously.

---

### **3. Randomized TTL (Jitter)**

- Add randomness to TTL so not all keys expire at once.
- Example: `Duration.ofMinutes(30 + new Random().nextInt(10))`.
- Prevents synchronized expiry stampedes.

---

### **4. Background Refresh (Write‑Behind)**

- Use scheduled jobs to refresh popular keys before expiry.
- Clients rarely see cache misses.
- Common in **insurance premium tables** or **interest rate slabs**.

---

## 🖼️ Mermaid Diagram: Stampede Handling Flow

```mermaid
flowchart TD
    A[Client Request] --> B{Cache Lookup}
    B -->|Hit| C[Return cached result]
    B -->|Miss| D{Is another thread refreshing?}
    D -->|Yes| E[Wait for result]
    D -->|No| F[Compute new value]
    F --> G[Store in Cache with TTL + Jitter]
    G --> H[Return result]
    E --> H
```

---

## 🎯 Interview Angle

If asked _“How do you prevent cache stampede?”_, you can say:

> “I use techniques like request coalescing so only one thread recomputes a missing value, soft TTLs to serve stale data while refreshing asynchronously, randomized TTLs to avoid synchronized expiry, and background refresh jobs for hot keys. For example, in my LoanEligibilityService, I synchronize on cache keys so only one request recomputes eligibility while others wait, preventing DB/API overload.”

---

## 🚀 Next Step

We’ve now covered **cache stampede handling**. Next, we can explore **cache consistency strategies** — ensuring cache stays correct when underlying DB changes (write‑through, write‑behind, invalidate‑on‑update).

👉 Do you want me to **show you cache consistency patterns (write‑through vs invalidate‑on‑update) in banking/insurance systems** next?