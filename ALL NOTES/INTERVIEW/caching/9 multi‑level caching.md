---
notion_page_id: 3f5db6aa-17a8-8167-9724-db4546964fe3
---
Perfect, Nav — let’s set up **multi‑level caching (Caffeine + Redis)** for our **LoanEligibilityService**. This is a common **industry pattern** in banking/insurance:

- **Level 1 (L1)**: **Caffeine** in‑memory cache → ultra‑fast, local to each JVM.
- **Level 2 (L2)**: **Redis** distributed cache → shared across all app instances.

This way, you get **speed** from Caffeine and **consistency** from Redis.

---

## ⚙️ Configuration: Multi‑Level Cache Manager

```java
@Configuration
@EnableCaching
public class CacheConfig {

    @Bean
    public CacheManager cacheManager(RedisConnectionFactory redisConnectionFactory) {
        // L1: Caffeine
        CacheManager caffeineCacheManager = new CaffeineCacheManager("loanEligibility");
        ((CaffeineCacheManager) caffeineCacheManager).setCaffeine(
                Caffeine.newBuilder()
                        .expireAfterWrite(10, TimeUnit.MINUTES) // short TTL for local cache
                        .maximumSize(1000)
        );

        // L2: Redis
        RedisCacheConfiguration redisConfig = RedisCacheConfiguration.defaultCacheConfig()
                .entryTtl(Duration.ofHours(2)) // longer TTL for distributed cache
                .disableCachingNullValues();

        CacheManager redisCacheManager = RedisCacheManager.builder(redisConnectionFactory)
                .cacheDefaults(redisConfig)
                .build();

        // Composite cache manager: tries Caffeine first, then Redis
        CompositeCacheManager compositeCacheManager =
                new CompositeCacheManager(caffeineCacheManager, redisCacheManager);
        compositeCacheManager.setFallbackToNoOpCache(false);

        return compositeCacheManager;
    }
}
```

---

## 🏦 Service Layer (unchanged)

```java
@Cacheable(value = "loanEligibility", key = "#customerId")
public LoanEligibilityResult checkEligibility(Long customerId) {
    Customer customer = customerRepository.findById(customerId)
            .orElseThrow(() -> new IllegalArgumentException("Customer not found"));

    int creditScore = creditScoreClient.fetchCreditScore(customer.getPanNumber());

    boolean eligible = creditScore > 700 && customer.getAnnualIncome() > 500000;

    return new LoanEligibilityResult(customerId, eligible, creditScore);
}
```

---

## 🖼️ Mermaid Diagram: Multi‑Level Cache Flow

```mermaid
flowchart TD
    A[Client Request checkEligibility] --> B{Check L1 Caffeine}
    B -->|Hit| C[Return cached result]
    B -->|Miss| D{Check L2 Redis}
    D -->|Hit| E[Return cached result]
    D -->|Miss| F[Fetch Customer from DB]
    F --> G[Fetch Credit Score from API]
    G --> H[Evaluate Eligibility]
    H --> I[Store result in Redis]
    I --> J[Store result in Caffeine]
    J --> K[Return LoanEligibilityResult]
```

---

## 🎯 Interview Angle

If asked _“How would you design caching for a banking system with multiple instances?”_, you can say:

> “I’d use a multi‑level caching strategy. L1 is Caffeine for ultra‑fast local lookups, L2 is Redis for distributed consistency. When a request comes in, the app first checks Caffeine. If it misses, it checks Redis. If Redis also misses, it queries DB + external APIs, evaluates eligibility, stores the result in Redis, and then populates Caffeine. This balances speed and scalability.”

---

## 🚀 Next Step

We’ve now mastered **multi‑level caching**. Next, we can move into **cache configuration tuning** — TTLs, eviction policies, and cache key strategies, which are critical in real‑world banking/insurance apps.

👉 Do you want me to **show you how to design TTL and eviction policies for this LoanEligibilityService** next, so you know exactly how long eligibility results should live in cache?