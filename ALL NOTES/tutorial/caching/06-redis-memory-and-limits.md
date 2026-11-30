---
notion_page_id: 3f5db6aa-17a8-81dd-ba54-ccf83111d3e6
---
# Redis Memory And Limits

Goal: understand how Redis uses memory, how to set limits, and how to inspect usage.

**Key ideas**
- Redis is in-memory, so size is limited by available RAM unless you set `maxmemory`.
- If `maxmemory` is set, Redis evicts keys based on the chosen policy.
- If `maxmemory` is not set, Redis can grow until the OS runs out of memory.

**What @Cacheable Does (Quick Recap)**
- `@Cacheable(cacheNames = "users", key = "#id")` checks Redis first.
- If the key exists, it returns cached data and skips the database.
- If missing, it loads from DB and stores it in Redis.

**Run Redis With Memory Limit (Docker)**
```bash
docker run --name redis-cache -p 6379:6379 -d redis redis-server --maxmemory 256mb --maxmemory-policy allkeys-lru
```

**Check Memory Usage**
```bash
docker exec -it redis-cache redis-cli INFO memory
```

Look for:
- `used_memory_human` for current consumption.
- `maxmemory_human` for the configured limit.

**Mermaid Diagram: Cache Flow + Redis Memory**
```mermaid
sequenceDiagram
  participant Client
  participant App as Spring Boot App
  participant Redis
  participant DB as Database

  Client->>App: GET /api/users/{id}
  App->>Redis: GET users::{id}
  alt Cache hit
    Redis-->>App: UserEntity (cached)
    App-->>Client: 200 OK (from cache)
  else Cache miss
    Redis-->>App: null
    App->>DB: SELECT user by id
    DB-->>App: UserEntity
    App->>Redis: SET users::{id} (with TTL)
    App-->>Client: 200 OK (from DB)
  end

  Note over Redis: Memory limited by maxmemory\nEviction policy applies when full
```

**Why `allkeys-lru`**
- Evicts least recently used keys across all caches.
- Good default for general-purpose caching.
