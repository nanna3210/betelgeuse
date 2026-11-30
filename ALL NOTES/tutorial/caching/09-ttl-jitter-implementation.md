---
notion_page_id: 3f5db6aa-17a8-81ca-8ce1-d51d04c5189e
---
# TTL Jitter Implementation

Goal: reduce cache stampede by adding randomness to each cached entry's TTL.

**Why jitter**
- If many keys expire at the same time, all requests hit the DB together.
- A small random offset spreads expirations across time.

**What we changed**
We moved the `users` cache to manual Redis caching so we can set a per-entry TTL.

Files:
- `C:\\Users\\Sai\\Desktop\\WORK\\nanna studying\\coding\\user-management-springboot\\src\\main\\java\\com\\nanna\\usermanagement\\user\\UserCacheService.java`
- `C:\\Users\\Sai\\Desktop\\WORK\\nanna studying\\coding\\user-management-springboot\\src\\main\\java\\com\\nanna\\usermanagement\\user\\UserService.java`
- `C:\\Users\\Sai\\Desktop\\WORK\\nanna studying\\coding\\user-management-springboot\\src\\main\\java\\com\\nanna\\usermanagement\\common\\RedisCacheConfig.java`

**How it works**
- `UserCacheService` writes users to Redis with a random TTL.
- `UserService.getById` now checks Redis first and only hits DB on a miss.
- `create` and `update` refresh the cache, `delete` evicts it.

**TTL values**
- Base TTL: 5 minutes
- Jitter: ±30 seconds

**Mermaid Diagram: Jittered Expiration**
```mermaid
timeline
  title Jittered TTL Example (5m ± 30s)
  T0 : Key A set (TTL 5m - 20s)
  T0 : Key B set (TTL 5m + 10s)
  T0 : Key C set (TTL 5m - 5s)
  T+4m40s : Key A expires
  T+4m55s : Key C expires
  T+5m10s : Key B expires
```
