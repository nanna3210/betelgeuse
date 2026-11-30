---
notion_page_id: 3f5db6aa-17a8-815c-add5-e9a096a3756a
---
# TTL And Cache Stampede

Goal: understand TTL and how to avoid multiple clients hammering the DB when cache expires.

**TTL basics**
- TTL (time-to-live) means a cached item expires automatically.
- In our app, TTL is 5 minutes (configured in `RedisCacheConfig`).
- When TTL expires, the next request will be a cache miss and hit the DB.

**Cache stampede**
- Many clients request the same key after it expires.
- Redis is empty for that key, so all requests hit the DB at once.
- This can overload the database.

**Common prevention tactics**
- Add a small random jitter to TTL (spreads expirations).
- Pre-warm cache for hot keys.
- Use request coalescing or locking (only one request refreshes the cache).

**Mermaid Diagram: Stampede Pattern**
```mermaid
sequenceDiagram
  participant Clients
  participant App
  participant Redis
  participant DB

  Note over Redis: Key expires (TTL)
  Clients->>App: Many requests for same id
  App->>Redis: GET users::{id}
  Redis-->>App: null (miss)
  App->>DB: SELECT user by id (N times)
  DB-->>App: UserEntity
  App->>Redis: SET users::{id}
  App-->>Clients: 200 OK
```

**Next upgrade we can add**
- TTL jitter in `RedisCacheConfig` or use a custom cache manager.
