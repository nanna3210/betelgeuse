# TTL (Time To Live)
This is one of the most important concepts in caching.
A beginner often thinks:
```text
Cache once
Use forever
```
But that's dangerous.
Because data changes.
---
# The Problem
Suppose customer details are cached.
```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return repository.findById(id).get();
}
```
---
**First request:**

```
getCustomer(101L);
```

Database returns:

```
Name: Nanna
City: Bhubaneswar
```

Spring caches it:

```
customers
└── 101 → Customer(Bhubaneswar)
```

After 2 days, the customer changes their city:

```
Database → Bangalore
Cache    → Bhubaneswar
```

The cache now contains **stale data** because it is out of sync with the database.
Cache has become stale.
---
# Solution: TTL
## TTL — Time To Live

**TTL (Time To Live)** defines how long a cache entry remains valid before it expires.

### Example: TTL = 10 Minutes

- **10:00 AM** → Customer `101` is cached.
    
- **10:05 AM** → Cache **Hit** — entry is still valid.
    
- **10:09 AM** → Cache **Hit** — entry is still valid.
    
- **10:10 AM** → TTL expires → entry is removed/expired.
    
- **Next request** → Cache **Miss** → Database → Fresh data → Cache again.

```mermaid
flowchart LR
    A["10:00 AM<br/>Customer 101 cached"] --> B["10:05 AM<br/>Cache HIT"]
    B --> C["10:09 AM<br/>Cache HIT"]
    C --> D["10:10 AM<br/>TTL EXPIRED"]
    D --> E["Next request<br/>Cache MISS"]
    E --> F["Database"]
    F --> G["Fresh data"]
    G --> H["Store in cache"]
```

# Visual Timeline
```text
10:00   Cache Created
  |
  |
  |
10:10   Cache Expired
```
Think of cache like milk.
```text
Milk has expiry date
Cache has TTL
```
After expiry:
```text
Throw it away
```
---
# Why TTL Is Important
Without TTL:
```text
Customer cached today
```
Still cached:
```text
Tomorrow
Next Week
Next Month
```
Possibly incorrect.
---
With TTL:
```text
Customer cached
      ↓
TTL expires
      ↓
Reload fresh data
```
Much safer.
---
# Banking Examples
|Data|Change Frequency|Typical TTL|Notes|
|---|---|--:|---|
|**Customer Profile**|Occasional|30 min|Refresh periodically|
|**Branch Details**|Rare|24 hrs|Changes infrequently|
|**Currency Exchange Rates**|Frequent|5 min|Keep data relatively fresh|
|**OTP**|Highly sensitive|5 min|Automatically deleted after expiry|
|**Interest Rates**|Daily/variable|1–24 hrs|Depends on business requirements|

depending on business requirements.
---
# Redis Example
# Redis TTL Example

Suppose Redis stores `customers::101` with a **TTL of 600 seconds (10 minutes)**. Redis keeps the entry until the TTL expires; for example, if it was cached at 10:00 AM, it expires at 10:10 AM. Once the TTL expires, Redis automatically removes the cache entry — no manual deletion code is required.

> **Important:** TTL applies to the **cache entry**, not the database record. The database record for Customer 101 still exists; only the Redis entry `customers::101` expires and is removed.

## What Happens After Expiry?

When the user requests `getCustomer(101L)` after the cache entry has expired, Spring checks the cache and gets a **Cache Miss** because `customers::101` is no longer present. Spring then executes the method, queries the database, and retrieves the latest customer data. The fresh data is stored in Redis again with a **new TTL**.

This process is called **cache re-population** — the cache is populated again after the previous entry expires.

---
# Real Production Flow
```text
Request
   |
   v
Redis
   |
   |
   +---- Found ?
            |
     Yes ----------> Return Data
            |
            No
            |
            v
       Database
            |
            v
       Store In Redis
            |
            v
       Return Data
```
This is happening millions of times every day in banking, e-commerce, and payment systems.

---
# Can Spring Set TTL?
Many developers try:
```java
@Cacheable(
    value = "customers",
    ttl = "10m"
)
```
❌ Invalid.

### Why Spring Cache Has No TTL Attribute

Spring Cache is an **abstraction**, so TTL is handled by the underlying cache provider. Different providers have different TTL capabilities and configurations.

|Cache Provider|Native TTL Support|
|---|---|
|**Redis**|✅ Yes|
|**Caffeine**|✅ Yes|
|**Hazelcast**|✅ Yes|
|**ConcurrentHashMap**|❌ No|


---
So TTL is configured in the cache provider, not in `@Cacheable`.

---
# Redis Example Conceptually
```yaml
spring:
  cache:
    type: redis
```
This property tells **Spring Boot which cache provider to use** for Spring's Cache Abstraction.

### Meaning
```
spring.cache.type = redis
             ↓
Spring Boot uses Redis as the CacheManager
             ↓
@Cacheable / @CachePut / @CacheEvict
             ↓
Redis
```
**Important:** This property selects the **cache provider**. It does **not** configure the TTL itself.
For Redis TTL, you configure the Redis cache settings separately.

### Configure TTL

For example, to make cached entries expire after **10 minutes**:
```yaml
spring:
  cache:
    type: redis
    redis:
      time-to-live: 10m

  data:
    redis:
      host: localhost
      port: 6379
```
**One important point:** `spring.cache.redis.time-to-live` configures the **default TTL for Spring's Redis caches**. If you need **different TTLs for different caches**—for example, customers = 30 min, exchange rates = 5 min—you generally configure a custom `RedisCacheManager`.

example
```text
customers      → 30 minutes
exchangeRates  → 5 minutes
branches       → 24 hours
```
You don't need:
```yaml
spring:
  cache:
    redis:
      time-to-live: ...
```
because we'll configure TTL programmatically.

### 2. Create `RedisCacheManager`
```java
@Configuration
@EnableCaching
public class RedisCacheConfig {

    @Bean
    public RedisCacheManager cacheManager(
            RedisConnectionFactory connectionFactory) {

        RedisCacheConfiguration defaultConfig =
                RedisCacheConfiguration.defaultCacheConfig()
                        .entryTtl(Duration.ofMinutes(10))
                        .disableCachingNullValues();

        Map<String, RedisCacheConfiguration> cacheConfigs = Map.of(
                "customers",
                defaultConfig.entryTtl(Duration.ofMinutes(30)),

                "exchangeRates",
                defaultConfig.entryTtl(Duration.ofMinutes(5)),

                "branches",
                defaultConfig.entryTtl(Duration.ofHours(24))
        );

        return RedisCacheManager.builder(connectionFactory)
                .cacheDefaults(defaultConfig)
                .withInitialCacheConfigurations(cacheConfigs)
                .build();
    }
}
```

### The important concept

Think of `RedisCacheManager` as the **manager that creates/configures individual Spring caches**:
```text
                          RedisCacheManager
                                │
          ┌────────────────┼────────────────┐
          ↓                                        ↓                                       ↓
      customers                             exchangeRates              branches
       30 min                                     5 min                           24 hrs
          │                                         │                                    │
          └────────────────┴────────────────┘
                                ↓
                                Redis
```

---
# Banking Use Case
Suppose:
```java
@Cacheable("loanEligibility")
public LoanResult checkEligibility(Long customerId)
```
You cannot cache forever.
Why?
Because:
```text
Salary changes
Credit score changes
Existing loans change
```
Eligibility changes.
A TTL such as:
```text
15 Minutes
```
may be appropriate.

---
# Common Interview Question
### Question
What happens when TTL expires?
### Answer
When TTL expires, the cache entry is removed automatically by the cache provider. The next request results in a cache miss, causing the application to fetch fresh data from the database and repopulate the cache.

---

# Another Interview Question
### Question
Can TTL be configured using `@Cacheable`?
### Answer
No. `@Cacheable` only defines caching behavior. TTL is configured in the underlying cache provider such as Redis, Caffeine, Hazelcast, or EhCache.

---
# One More Important Concept
TTL solves:
```text
Stale Data Problem
```
But introduces:
```text
Cache Misses After Expiry
```
### Choosing the Right TTL

TTL is a trade-off between **data freshness** and **cache efficiency**.

|TTL|Effect|
|---|---|
|**Very Short**|Fresher data, but more cache misses and database calls|
|**Very Long**|Fewer cache misses and DB calls, but higher risk of stale data|
|**Appropriate TTL**|Balances data freshness, performance, and database load|

> **Key Point:** Choosing the right TTL is primarily a **business requirement**, not just a technical decision.
---
TTL vs `@CachePut`
Absolutely. Here's a consolidated interview-quality document that combines both discussions into a single set of notes you can save.
# Cache TTL vs `@CachePut` — Why Both Are Needed
## Introduction
Many developers wonder:
> **"If I am using `@CachePut`, why do I need a TTL (Time-To-Live) on my cache?"**
The answer is that **`@CachePut` and TTL solve different problems.** They complement each other rather than replace one another.
---
# What is `@CachePut`?
`@CachePut` updates the cache whenever the annotated method is executed.
```java
@CachePut(value = "products", key = "#product.id")
public Product updateProduct(Product product) {
    return repository.save(product);
}
```
### Flow
```
Client
   │
   ▼
Update Product API
   │
   ▼
Update Database
   │
   ▼
Update Cache
```
After execution
```
Database
Product 101 → ₹150
Cache
Product 101 → ₹150
```
Both database and cache remain synchronized.
---
# Limitation of `@CachePut`
`@CachePut` executes **only if the application calls that method**.
If the method is never executed,
```
No Cache Update
```
This creates situations where the cache becomes stale.
---
# Example 1 – Database Updated Outside Your Application
Suppose another system updates the database.
Examples include:
- Another Microservice
- SQL Script
- Batch Job
- Kafka Consumer
- ETL Process
- Stored Procedure
- Admin Portal
```
Database
Product 101 → ₹200
```
Cache still contains
```
Product 101 → ₹150
```
Since your application's `updateProduct()` method was never called,
```
@CachePut never executes.
```
Users continue receiving outdated data.
---
# How TTL Solves This
Assume TTL = **10 minutes**
```
10:00
Cache
101 → ₹150
Database
101 → ₹150
```
At **10:05**
Another application updates the database.
```
Database
101 → ₹200
Cache
101 → ₹150
```
At **10:10**
TTL expires.
```
Cache Entry Deleted
```
Next request
```
GET /products/101
```
```
Cache Miss
       │
       ▼
Read Database
       │
       ▼
Cache Updated
```
Now
```
Cache
101 → ₹200
```
The stale data disappears automatically.
---
# Example 2 – Read-Only Applications
Some applications never update data.
Examples:
- Weather Service
- Currency Exchange Rates
- Cricket Scores
- Stock Prices
- News Headlines
These applications only read data.
There is no method that executes




---

## 🧠 The Core Question to Ask First

For each data source, ask:

1. **How often does it change?**
2. **How bad is stale data?** (Would a user notice? Would it cause harm?)
3. **What's the request volume?**
4. **Who is the source?** (Do they rate-limit? Charge per call?)

The answers determine your **TTL** and **eviction strategy**.

---

## 📊 Comparison Table

| Data | Changes every | Stale is... | Cache TTL | Best strategy |
|---|---|---|---|---|
| **Weather** | ~10–30 min | Annoying | 5–15 min | Time-based (TTL) |
| **Currency rates** | Every few seconds (real markets) | **Financial risk** | 1–60 sec | Very short TTL + ETag |
| **Cricket scores** | Every ball (~30 sec) | Annoying | 10–30 sec (live) / hours (finished) | Short TTL, event-driven |
| **Stock prices** | Milliseconds (trading hours) | **Legal risk** | 0–5 sec (live) | Usually **don't cache** or push via WebSocket |
| **News headlines** | Minutes–hours | Outdated | 1–15 min | TTL + background refresh |

---

## 🎯 The Decision Framework

```mermaid
flowchart TB
    Start["Data source"] --> Q1{"How often does<br/>it change?"}

    Q1 -->|"Every second"| Q2{"Is stale data<br/>dangerous?"}
    Q1 -->|"Every few minutes"| Q3{"Do users<br/>tolerate staleness?"}
    Q1 -->|"Rarely (hours)"| Cache["✅ Cache long<br/>(1h+ TTL)"]

    Q2 -->|"YES (money/legal)"| NoCache["❌ Don't cache<br/>OR WebSocket push"]
    Q2 -->|"No (just scores)"| Short["✅ Cache very short<br/>(5–30s)"]

    Q3 -->|"Yes (weather, news)"| Medium["✅ Cache medium<br/>(5–15 min)"]
    Q3 -->|"No (live events)"| Short

    style NoCache fill:#ffe6e6,stroke:#cc0000
    style Cache fill:#e6ffe6,stroke:#00aa00
    style Short fill:#fff4cc,stroke:#cc9900
    style Medium fill:#e6ffe6,stroke:#00aa00
```

---

## 🌦️ 1. Weather — ✅ Cache (5–15 min)

- Weather **does** change, but slowly. Temperature at a city doesn't flip every second.
- The upstream provider (OpenWeather, etc.) **charges per call** and **rate-limits**.
- Caching is **essential** — both for performance AND for cost.

**Strategy:**
```java
@Cacheable(value = "weather", key = "#city", 
           unless = "#result == null")
// TTL = 10 minutes via Caffeine/Redis config
public Weather getWeather(String city) { ... }
```

**Cache key:** city (+ maybe units, language).  
**TTL:** 10 min for current weather. 1 hour for forecasts.

---

## 💱 2. Currency Exchange Rates — ⚠️ Cache, but VERY short (1–60 sec)

- Real markets move every few seconds.
- Showing a stale rate → user may make a **bad financial decision**.
- But **not** caching → you'll hammer the FX provider and get blocked.

**Strategy:**
```java
@Cacheable(value = "fx", key = "#from + ':' + #to + ':' + #date")
// TTL = 30 seconds
public BigDecimal getRate(String from, String to, LocalDate date) { ... }
```

**Special case: historical rates** — these **never change**. Cache them **forever** (or 24 h):

```java
@Cacheable(value = "fxHistorical", key = "#from + ':' + #to + ':' + #date")
public BigDecimal getHistoricalRate(...) { ... }
// TTL = 24 hours or infinite
```

**Distinguish "live rate" from "historical rate" — they need opposite TTLs.**

---

## 🏏 3. Cricket Scores — ✅ Cache, event-aware

Cricket is unique: **matches have states**.

| Match state | How often it changes | TTL |
|---|---|---|
| **Live** (in progress) | Every ball (~30s) | 10–30 seconds |
| **Innings break** | Rarely (5 min) | 1–2 minutes |
| **Finished** | **Never** | Cache forever |
| **Scheduled** | Only start time | Cache for hours |

**Strategy:** a **state-aware TTL**. Finished matches → long TTL. Live matches → short TTL.

```java
@Cacheable(value = "cricket", key = "#matchId")
public MatchScore getScore(String matchId) { ... }
// Custom TTL based on match status
```

Also: use **WebSocket push** for live scores in an app — cache is only for the first load and fallback.

---

## 📈 4. Stock Prices — ❌ Usually DON'T cache (or 0–5s at most)

This is the **dangerous one**.

- Prices can change **within milliseconds** during trading.
- Displaying a stale price can cause:
  - **Regulatory issues** (SEC, SEBI — financial data must be accurate)
  - **Legal liability**
  - **User trust destruction**
  - Financial loss for the user

**Strategy:**

| Use case | Cache? |
|---|---|
| Real-time trading UI | ❌ **Never cache** — use WebSocket / streaming |
| Public "last traded price" page | ⚠️ Cache 1–5 sec |
| Historical EOD closing prices | ✅ Cache for hours/days (they're fixed) |
| Moving averages, charts | ✅ Cache for the aggregation window |

**Golden rule:** the more money is at stake, the shorter (or zero) the TTL.

---

## 📰 5. News Headlines — ✅ Cache (1–15 min)

- Headlines update every few minutes.
- Users won't notice 5-minute staleness.
- Upstream (NewsAPI, etc.) often **rate-limits hard**.

**Strategy:**
```java
@Cacheable(value = "news", key = "#category + ':' + #region")
// TTL = 5 minutes
public List<Headline> getTopHeadlines(String category, String region) { ... }
```

**Bonus: background refresh.** Instead of lazy reload on miss, run a **scheduled job** that refreshes the cache **before** TTL expires. Users never see the miss → always fast.

```java
@Scheduled(fixedRate = 5 * 60 * 1000)
@CachePut(value = "news", key = "'top:world'")
public List<Headline> refreshWorldNews() { ... }
```

---

## 🎯 Summary Decision Matrix

| Data | Cache? | TTL | Key idea |
|---|---|---|---|
| **Weather** | ✅ Yes | 5–15 min | Cost + rate-limit savings |
| **Currency (live)** | ✅ Yes | 1–60 sec | Financial risk limits TTL |
| **Currency (historical)** | ✅ Yes | Forever | Immutable data |
| **Cricket (live)** | ✅ Yes | 10–30 sec | Event-driven, state-aware |
| **Cricket (finished)** | ✅ Yes | Forever | Immutable |
| **Stocks (live)** | ❌ No / WebSocket | 0–5 sec | Regulatory + trust |
| **Stocks (EOD)** | ✅ Yes | Hours | Immutable |
| **News** | ✅ Yes | 1–15 min | Rate-limit savings |

---


## ⚡ Bonus: Push vs Pull for Live Data

For **very live** data (stock prices, live scores):

```mermaid
flowchart LR
    subgraph PULL["Pull (cache)"]
        C1[Client] -->|"GET /price"| S1[Server]
        S1 -->|"cache check"| Cache[(Cache)]
        Cache -->|MISS| Upstream1[Upstream API]
    end

    subgraph PUSH["Push (WebSocket)"]
        Upstream2[Upstream API] -->|"stream"| S2[Server]
        S2 -->|"push every tick"| C2[Client]
    end

    style PULL fill:#e6f0ff,stroke:#0066cc
    style PUSH fill:#e6ffe6,stroke:#00aa00
```












```java
@CachePut
```
So how does the cache refresh?
Answer:
```
TTL
```
After expiration
```
Cache expires
      │
      ▼
Fresh API Call
      │
      ▼
New Cache Entry
```
---
# Example 3 – Employee Management System
Suppose employee data is managed in an HR application.
Your service only reads employee information.
```
Your Application
       │
       ▼
Redis Cache
       │
       ▼
HR Database
```
When HR updates employee information,
your application never executes
```java
@CachePut
```
Therefore
```
TTL is required
```
to eventually remove stale data.
---
# Example 4 – Application Crash
Suppose
```
Update Database
```
succeeds,
but
```
Application crashes
```
before cache update.
Result
```
Database
Salary = 90000
Cache
Salary = 80000
```
Without TTL
```
Wrong value remains forever.
```
With TTL
```
Cache automatically expires.
Fresh value is loaded from the database.
```
TTL acts as a safety net.
---
# OTP – The Best Real-World Example of TTL
OTP is probably the easiest example to understand TTL.
When a user requests an OTP,
```
Generate OTP
      │
      ▼
Store in Redis
```
```
Key
OTP:user123
Value
483921
TTL
5 Minutes
```
Redis
```
OTP:user123
483921
Expires in 5 minutes
```
---
## User Verifies OTP
Application
```java
String otp = redisTemplate.opsForValue().get("OTP:user123");
```
If OTP matches
```
Login Successful
```
Usually
```java
redisTemplate.delete("OTP:user123");
```
removes it immediately.

---
## User Never Uses OTP
Suppose the user closes the browser.
Without TTL
```
OTP:user123
483921
```
remains forever.
Imagine
```
10 Million OTPs generated daily
20%
never used
```
That leaves
```
2 Million expired OTPs every day
```
After one month
```
60 Million useless OTPs
```
wasting Redis memory.

---
## TTL Solves It
Store OTP with
```
TTL = 5 Minutes
```
After five minutes
```
Redis automatically deletes the key.
```
No scheduler.
No cleanup job.
No manual deletion.
Everything happens automatically.

---
# Why `@CachePut` Cannot Replace TTL
Suppose
```java
@CachePut("otp")
public String generateOtp(String userId) {
    return createOtp();
}
```
This only stores the OTP.
It does **not** remove it after five minutes.
`@CachePut` simply means
> "Whenever this method executes, update the cache."
It does **not** mean
> "Automatically delete this entry after a specified duration."
That is exactly what TTL is designed for.

---
# Redis Example
Store OTP with expiration
```java
redisTemplate.opsForValue()
             .set("OTP:user123", otp, Duration.ofMinutes(5));
```
Equivalent Redis command
```
SET OTP:user123 483921 EX 300
```
After 300 seconds
```
Redis deletes the key automatically.
```

```mermaid
flowchart LR
    App["Your Java code<br/>redisTemplate.set(...)"] -->|"SET key value EX 300"| Redis[(Redis)]

    Redis --> Store["Store in memory:<br/>key = OTP:user123<br/>value = 483921<br/>TTL = 300s"]

    Store --> Tick["⏱️ Timer counts down"]

    Tick -->|"after 300 seconds"| Delete["🗑️ Redis auto-deletes<br/>the key"]

    Tick -->|"within 300s"| Read["User submits OTP<br/>→ app reads it back"]

    style Store fill:#e6ffe6,stroke:#00aa00
    style Delete fill:#ffe6e6,stroke:#cc0000
    style Redis fill:#800000,color:#fff
```

## OTP SERVICE 

```java
@Service
public class OtpService {

    @Autowired
    private RedisTemplate<String, Object> redisTemplate;

    private static final Duration OTP_TTL = Duration.ofMinutes(5);
    private static final String PREFIX = "OTP:";

    public void generate(String userId) {
        String otp = String.format("%06d", new Random().nextInt(999999));
        redisTemplate.opsForValue()
            .set(PREFIX + userId, otp, OTP_TTL);
    }

    public boolean verify(String userId, String input) {
        String key = PREFIX + userId;
        Object stored = redisTemplate.opsForValue().get(key);

        if (stored == null) return false;             // expired or never existed
        if (!stored.equals(input)) return false;       // wrong code

        redisTemplate.delete(key);                     // one-time use
        return true;
    }
}
```
---
```mermaid
flowchart TB
    subgraph RT["🔧 RedisTemplate (Imperative)"]
        A1["Your code"] -->|"redisTemplate.opsForValue().set(key, val, ttl)"| R1[(Redis)]
        A1 -->|"redisTemplate.opsForValue().get(key)"| R1
        A1 -->|"redisTemplate.delete(key)"| R1
        Note1["You control everything.<br/>TTL passed per call."]
    end

    subgraph CM["🔧 CacheManager (Declarative)"]
        A2["Your code<br/>service.getWeather(city)"] -->|"@Cacheable"| Proxy["Spring Proxy"]
        Proxy -->|"lookup"| R2[(Redis)]
        Proxy -->|"MISS → run method → store"| R2
        Config["CacheManager config<br/>TTL per cache name"] -.-> Proxy
        Note2["Spring controls everything.<br/>TTL from config."]
    end

    style R1 fill:#800000,color:#fff
    style R2 fill:#800000,color:#fff
    style Note1 fill:#e6f0ff,stroke:#0066cc
    style Note2 fill:#e6ffe6,stroke:#00aa00
```


** when you directly use `RedisTemplate`, you are not using the Spring Cache proxy mechanism**.

There are two different approaches:

|Approach|Proxy involved?|How caching happens|
|---|---|---|
|`@Cacheable`, `@CachePut`, `@CacheEvict`|✅ Yes|Spring AOP proxy intercepts the method|
|`RedisTemplate`|❌ No|You directly call Redis operations|

### With `@Cacheable`

```java
@Cacheable("customers")
public Customer getCustomer(Long id) {
    return repository.findById(id).get();
}
```

The call goes through the **Spring proxy**:

```text
Caller
  ↓
Spring Proxy
  ↓
Check Redis Cache
  ↓
HIT → return cached value
MISS → execute method → store result
```

You don't explicitly call Redis.

### With `RedisTemplate`

```java
public Customer getCustomer(Long id) {

    Customer customer = redisTemplate.opsForValue()
            .get("customers:" + id);

    if (customer == null) {
        customer = repository.findById(id).get();

        redisTemplate.opsForValue()
                .set("customers:" + id, customer);
    }

    return customer;
}
```

Here **you are directly controlling Redis**:

```text
Caller
  ↓
Your method
  ↓
RedisTemplate
  ↓
Redis
```

There is no `@Cacheable` interception involved.

### The key distinction

`RedisTemplate` is a **Redis client abstraction**.

`@Cacheable` is a **Spring Cache abstraction that uses AOP/proxies**.

So you can think of it as:

```text
@Cacheable
    ↓
Spring Cache
    ↓
RedisCacheManager
    ↓
Redis
```

versus:

```text
Your code
    ↓
RedisTemplate
    ↓
Redis
```


# Other Common TTL Use Cases
|Use Case|Typical TTL|
|---|---|
|OTP|2–10 minutes|
|Password Reset Token|15–30 minutes|
|Email Verification Token|24 hours|
|Login Session|30 minutes or more|
|Rate Limiter Counters|1 minute|
|Temporary Shopping Cart|30 minutes|
|Distributed Lock|Few seconds/minutes|
|API Response Cache|Few minutes|
|Weather Data|5–10 minutes|
|Currency Exchange Rates|15–60 minutes|
---
# `@CachePut` vs TTL
|Feature|`@CachePut`|TTL|
|---|---|---|
|Updates cache after method execution|✅|❌|
|Automatically expires entries|❌|✅|
|Prevents stale data forever|❌|✅|
|Works if DB updated by another service|❌|✅|
|Cleans up unused cache entries|❌|✅|
|Useful for write operations|✅|❌|
|Useful for temporary data|❌|✅|
|Acts as a safety net|❌|✅|
---
# When Should You Use Each?
### Use `@CachePut`
- Data updated through your application
- Keep cache immediately synchronized
- Write operations
- CRUD APIs
Examples
- Update Customer
- Update Product
- Update Employee
---
### Use TTL
- Temporary data
- OTP
- Sessions
- Tokens
- Frequently changing data
- Read-only caches
- Data updated by external systems
- Automatic cleanup of stale entries
---
# Enterprise Best Practice
Large-scale systems rarely rely on only one mechanism.
They combine:
```
Application Update
        │
        ▼
Database Updated
        │
        ▼
@CachePut updates cache immediately
        │
        ▼
TTL eventually expires entries
        │
        ▼
Fresh data loaded automatically when required
```
This provides:
- Immediate consistency after known updates.
- Automatic cleanup of stale or unused entries.
- Protection against external database updates.
- Recovery from application failures or missed cache updates.
- Efficient memory management.
---
# Interview Answer (Best Answer)
> **`@CachePut` and TTL serve different purposes and are often used together. `@CachePut` updates the cache immediately after a method executes, ensuring consistency when the application itself modifies the data. However, it only works if that specific method is invoked. If data changes outside the application—such as through another microservice, a batch job, direct database updates, or if a cache update fails—the cached value can become stale. TTL (Time-To-Live) acts as a safety net by automatically expiring cache entries after a configured duration, ensuring stale data is eventually removed. TTL is also essential for temporary data like OTPs, sessions, password reset tokens, and rate-limiting counters, where entries should disappear automatically even if they are never accessed again. In enterprise applications, the recommended approach is to use `@CachePut` (or `@CacheEvict`) for immediate cache consistency after writes, and TTL to guarantee eventual freshness and automatic cleanup.**
---
## One-line Summary to Remember
> **`@CachePut` keeps the cache consistent when your application writes data, whereas TTL guarantees that stale or temporary data never lives forever. Enterprise applications use both together for correctness, resilience, and efficient memory management.**