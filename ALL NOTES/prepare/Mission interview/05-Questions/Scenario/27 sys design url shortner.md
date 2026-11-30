---
notion_page_id: 3f5db6aa-17a8-81cc-80aa-cdde382a9e07
---
Nice — let’s design a production-ready **URL shortening system** (like bit.ly / tinyurl). I’ll cover goals, APIs, data model, ID-generation strategies, storage, caching, scaling, availability, analytics, security, and show sequence diagrams (Mermaid) for both **create** and **redirect** flows. I’ll also include tradeoffs and practical notes you can implement.

---

# 1 — Goals & Requirements

**Functional**

- Create short URL from long URL. (`POST /shorten`)
    
- Redirect a short URL to the original long URL. (`GET /{short}`)
    
- Support custom aliases (e.g. `abc.com/cool`) and optional TTL/expiry.
    
- Provide simple analytics (clicks, timestamp, geo/IP) per short URL.
    
- Allow user-level quotas and optional authentication for custom aliases.
    

**Non-functional**

- Low-latency redirect (≤ 10–20 ms at edge ideally).
    
- High availability and horizontal scalability.
    
- Handle large scale: billions of short links, millions of redirects/sec (design to scale).
    
- Durable (persist data), eventual consistency ok for analytics.
    
- Prevent abuse and spam.
    

---

# 2 — High-level components

- **API Gateway / Load Balancer** — routes requests.
    
- **Shortener Service (App servers)** — handles create, validation, custom alias logic.
    
- **Redirect Service (fast, stateless)** — very lightweight, reads mapping and redirects.
    
- **Primary Storage (DB)** — stores mapping short → long + metadata.
    
- **Cache (Redis / in-memory)** — for hot mappings; primary path for redirects.
    
- **ID Generation / Sequence Service** — generates unique IDs (counter, Snowflake, etc.).
    
- **Analytics Pipeline** — Kafka / message queue + processing for click tracking.
    
- **Admin / Auth Service** — user quotas, authentication for custom aliases.
    
- **Malware check / URL safety service** — scan long URLs.
    
- **Monitoring / Logging / Alerting**
    

Diagram (high-level):

```mermaid
flowchart LR
  Client --> LB[Load Balancer / API GW]
  LB --> ShortSvc[Shortener Service]
  LB --> RedirectSvc[Redirect Service]

  ShortSvc --> IDGen[ID Generation Service]
  ShortSvc --> DB[(Primary DB)]
  ShortSvc --> URLScanner[Malware/Scan]
  ShortSvc --> MQ[Kafka]

  RedirectSvc --> Cache[Redis Cache]
  RedirectSvc --> DB
  RedirectSvc --> MQ
  MQ --> AnalyticsSvc[Analytics Processor] --> AnalyticsDB[(Analytics DB)]
```

---

# 3 — Data model

Relational / NoSQL both possible. Use a simple key-value table for mapping, plus metadata.

**Primary mapping table (SQL-like)**

```sql
CREATE TABLE url_mapping (
  short_key VARCHAR(16) PRIMARY KEY,  -- e.g., "aZ3b9F"
  long_url TEXT NOT NULL,
  user_id BIGINT NULL,
  custom_alias BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP,
  expires_at TIMESTAMP NULL,
  redirect_count BIGINT DEFAULT 0,
  meta JSONB NULL  -- optional (tags, title)
);
```

**Analytics event (append-only)**

```sql
CREATE TABLE click_events (
  id BIGSERIAL PRIMARY KEY,
  short_key VARCHAR(16),
  ts TIMESTAMP,
  ip INET,
  user_agent TEXT,
  country CHAR(2),
  referrer TEXT
);
```

If using Dynamo/Cassandra:

- Primary table: `PK = short_key`, store `long_url`, `meta`, `created_at`, `expires_at`, `redirect_count` (or store counts elsewhere).
    

---

# 4 — Unique ID / short key generation

You must generate compact, unique short keys. Tradeoffs: simple counter vs hash vs random vs Snowflake vs custom.

Options:

1. **Auto-increment counter + encode (Base62)**
    
    - Maintain a global counter (DB sequence or ID service).
        
    - Encode the integer into Base62 (`0-9a-zA-Z`) → compact string.
        
    - Example: `counter = 12543124` → `base62 = "4Z3k"`.
        
    - Pros: compact predictable length (e.g., 6 chars yields large space), no collisions.
        
    - Cons: needs a centralized sequence or sharded sequences.
        
2. **Hash of URL (e.g., MD5 → base62)**
    
    - Hash long URL and truncate to fixed length.
        
    - Must handle collisions: check DB; on collision append extra bits or re-hash.
        
    - Pros: idempotent (same URL → same short, if desired).
        
    - Cons: collisions, potential predictable and not uniformly distributed if truncated.
        
3. **Random short keys (cryptographically random)**
    
    - Generate random 6-8 char string, attempt insert; on conflict retry.
        
    - Pros: decentralized, simple.
        
    - Cons: probability of collision with many entries; requires retries and DB uniqueness enforcement.
        
4. **Distributed ID (Snowflake-like) + encode**
    
    - Use time + node + sequence to produce large unique ID per app instance, encode to base62.
        
    - Pros: decentral, monotonic.
        
    - Cons: longer IDs; still encode to shrink.
        

**Recommendation:** For scalable systems, use **sharded/counter per node** or **Snowflake** and Base62 encode. For idempotent behavior (same URL -> same short), use hashed approach plus collision handling.

**Base62 encoding pseudo-code (Java-like)**

```java
String alphabet = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";
String encodeBase62(long num) {
    StringBuilder sb = new StringBuilder();
    while (num > 0) {
        int rem = (int)(num % 62);
        sb.append(alphabet.charAt(rem));
        num /= 62;
    }
    return sb.reverse().toString();
}
```

Length planning: `62^6 ≈ 56.8B` keys with 6 chars — large enough for many systems.

---

# 5 — Redirect flow (fast path)

We want redirect to be super fast — single hop to cache ideally.

Sequence (happy path):

```mermaid
sequenceDiagram
  participant Client
  participant LB
  participant RedirectSvc
  participant Cache
  participant DB

  Client->>LB: GET /{short}
  LB->>RedirectSvc: forward
  RedirectSvc->>Cache: GET short_key
  Cache-->>RedirectSvc: long_url (hit)
  RedirectSvc-->>Client: 301 Location: long_url
  Note over RedirectSvc,Cache: Async: increment counter, send click event to MQ
```

If cache miss:

- RedirectSvc queries DB → returns long_url → serve redirect → populate cache.
    

Important: **use TTL on cache and soft-eviction**. Cache key = `short_key` -> `long_url`. For very high throughput, use consistent hashing to distribute cache keys across Redis cluster.

---

# 6 — Create flow

Sequence for creating short URL (custom alias or auto-generated):

```mermaid
sequenceDiagram
  participant Client
  participant LB
  participant ShortSvc
  participant IDGen
  participant URLScanner
  participant DB
  participant MQ

  Client->>LB: POST /shorten {long_url, custom_alias?}
  LB->>ShortSvc: forward
  ShortSvc->>URLScanner: scan long_url
  URLScanner-->>ShortSvc: ok
  ShortSvc->>IDGen: request id  (or compute hash)
  IDGen-->>ShortSvc: unique_id
  ShortSvc->>DB: INSERT(short_key, long_url, meta)
  DB-->>ShortSvc: ack
  ShortSvc-->>Client: 201 {short_url}
  ShortSvc->>MQ: send creation event (analytics, replication)
```

If `custom_alias` provided:

- Validate uniqueness: check DB for existing alias; if exists -> return 409 Conflict.
    

For idempotency (avoid duplicates), you can:

- Option A: check if long_url already exists for the same user (index on long_url + user); return existing short.
    
- Option B: always create new mapping (less dedup).
    

---

# 7 — Caching strategy

- **Cache for read / redirects**: Redis cluster with LRU + TTL. Key = `short:<short_key>` → value = `{long_url, expires_at}`.
    
- **Write-through vs write-back**: For create, populate cache after DB insert (write-through warm cache). For redirect, if cache misses, populate on read.
    
- **Hotkeys**: Some URLs become extremely hot — use local in-process cache (e.g., Guava Caffeine) on each app server + TTL, and Redis as second layer.
    

---

# 8 — Partitioning / Scaling the DB

- Partition the DB by `short_key` using consistent hashing when using multiple DB shards.
    
- Approach:
    
    - Use **sharding**: shard id = `hash(short_key) % N_shards`.
        
    - Each shard contains a subset; each shard has replication for HA (primary + read replicas).
        
- For relational DB: use multiple DB instances and a Router layer to pick correct shard.
    
- For NoSQL (Cassandra / DynamoDB): natural partitioning by key.
    

**Replication**

- Keep replication between replicas in same region (async or semi-sync).
    
- For global deployments, store primary in one region for writes or use consistent hashing so writes can be local to data center (complex).
    

---

# 9 — Analytics & Counters

- For each redirect, you may want to increment `redirect_count`. Doing this synchronously on DB under heavy load is costly.
    
- Prefer **async event pipeline**:
    
    - RedirectSvc publishes `click_event` to Kafka (or Redis stream) with `short_key`, timestamp, ip, UA.
        
    - Analytics processors consume events and update aggregates in a data store (e.g., ClickHouse, BigQuery) and periodically update `redirect_count` (batch update to DB).
        
- For near real-time counters, you can use Redis counters and periodically flush to DB.
    

---

# 10 — Caching and Consistency tradeoffs

- Redirect must be fast: prefer **cache-first**. Slight delay in showing analytics / counts is fine (eventual consistency).
    
- If you allow **custom alias deletion** or update, ensure you invalidate cache on update.
    
- TTL on cache must respect `expires_at` metadata.
    

---

# 11 — Security & Abuse prevention

- **Validate submitted URL**: enforce scheme `http/https`, check for open redirect chains, and scan for malware (via URLScanner).
    
- **Rate limits**: per IP and per user (avoid bulk creation abuse).
    
- **CAPTCHA / email verification** for unauthenticated bulk creation.
    
- **Custom alias quotas**: only authenticated users can create custom aliases or require payment.
    
- **Blocklist**: maintain blocklist domains and patterns.
    
- **HTTPS only**: serve short links with TLS; also enable HSTS.
    

---

# 12 — Fault tolerance & HA

- Stateless app servers behind LB — scale horizontally.
    
- Use **multi-AZ / multi-region** for DB replicas.
    
- Use retries and exponential backoff between services; for redirect, rely on cache and DB fallback.
    
- Provide **graceful degradation**: if DB down but cache contains mapping, serve cached redirects.
    
- For global scale, replicate data or utilize partitioning to keep writes local and replicate asynchronously.
    

---

# 13 — Metrics & Monitoring

- Track: QPS (redirects/sec), create/sec, error rates (404 on redirect), cache hit ratio, queue lag (Kafka), DB latency.
    
- Alerts: high 5xx, low cache hit ratio, backlog in analytics, DB primary failover.
    

---

# 14 — Capacity planning example

- Suppose expected 1M redirects/sec globally.
    
    - Cache layer needs to support that throughput (Redis cluster scaling).
        
    - Redirect service must be highly optimized (no heavy logic).
        
- Key space: choose short length:
    
    - 6 char Base62 → 62^6 ≈ 56.8 billion. If you need >56B, use length 7.
        
- Storage: if each mapping averages 500 bytes → 56B keys → unrealistic; plan for tens/hundreds of billions only if necessary. Use cost estimates.
    

---

# 15 — Sequence diagrams (Mermaid)

**Create short URL**

```mermaid
sequenceDiagram
  participant Client
  participant LB
  participant ShortSvc
  participant IDGen
  participant URLScanner
  participant DB
  participant MQ

  Client->>LB: POST /shorten {long_url, custom_alias?}
  LB->>ShortSvc: forward
  ShortSvc->>URLScanner: validate/scan long_url
  URLScanner-->>ShortSvc: OK
  ShortSvc->>IDGen: generate id
  IDGen-->>ShortSvc: id
  ShortSvc->>DB: INSERT(short_key, long_url, meta)
  DB-->>ShortSvc: OK
  ShortSvc->>Cache: set(short_key -> long_url)
  ShortSvc->>MQ: publish create_event
  ShortSvc-->>Client: 201 {short_url}
```

**Redirect (read-heavy fast path)**

```mermaid
sequenceDiagram
  participant Client
  participant LB
  participant RedirectSvc
  participant Cache
  participant DB
  participant MQ

  Client->>LB: GET /{short}
  LB->>RedirectSvc: forward
  RedirectSvc->>Cache: GET short_key
  alt cache hit
    Cache-->>RedirectSvc: long_url
    RedirectSvc-->>Client: 301 Location: long_url
    RedirectSvc->>MQ: publish click_event (async)
  else cache miss
    Cache-->>RedirectSvc: MISS
    RedirectSvc->>DB: SELECT long_url FROM url_mapping WHERE short_key=...
    DB-->>RedirectSvc: long_url
    RedirectSvc->>Cache: SET short_key => long_url
    RedirectSvc-->>Client: 301 Location: long_url
    RedirectSvc->>MQ: publish click_event (async)
  end
```

---

# 16 — Edge cases & important considerations

- **Custom alias conflicts** → return 409.
    
- **Vanity / paid aliases** → extra validation and reserved list.
    
- **URL updates/deletes** → invalidate cache and propagate to replicas.
    
- **Redirect loops** (short → short) → detect and break loops.
    
- **SEO**: use `301` for permanent redirect; use metrics while deciding caching.
    
- **Short key predictability**: counters make predictable keys; randomize for privacy if needed.
    
- **GDPR / privacy**: handle user data (analytics) carefully.
    

---

# 17 — Tech stack suggestions (example)

- App: Java/Spring Boot, Go, Node.js — stateless microservices
    
- Cache: Redis cluster (sharded)
    
- DB: PostgreSQL cluster for mapping (or DynamoDB/Cassandra for horizontal scale)
    
- ID Gen: Snowflake or redis atomic counters per shard
    
- Queue: Kafka for click events
    
- Analytics: ClickHouse / BigQuery for OLAP
    
- URL scanning: external service / malware DB
    
- LB: Envoy / NGINX + Cloud LB (Route53 / GSLB if multi-region)
    

---

# 18 — Practical minimal implementation steps

1. Implement `POST /shorten` service with:
    
    - URL validation and sanitation
        
    - ID generation (counter + base62)
        
    - DB insert (unique constraint)
        
    - Return short URL
        
2. Implement `GET /{short}`:
    
    - Check Redis cache
        
    - If miss, DB lookup -> populate cache -> redirect (HTTP 301)
        
3. Add background worker to consume click events for analytics
    
4. Add rate limit and URL-checker
    
5. Add monitoring and alerts
    

---

If you want, I can next:

- Provide a **small runnable implementation** (Spring Boot or Node) for both `POST` and `GET` (with Redis + PostgreSQL mocks), or
    
- Show **code for Base62 + Snowflake** and DB schema SQL, or
    
- Draw a **detailed deployment diagram** for multi-region setup.
    

Which one would you like me to produce now?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

