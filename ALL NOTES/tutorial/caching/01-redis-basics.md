---
notion_page_id: 3f5db6aa-17a8-8125-87f3-f78842ef864c
---
# Redis Basics

What Redis is:
- In-memory key-value data store.
- Used for caching because it is fast and external to your app.

Why use Redis for caching:
- Avoid repeat DB queries for hot data.
- Share cache between multiple app instances.
- Control time-to-live (TTL) for data freshness.

What we cache in this app:
- Individual users by `id`.
- Cache key is the UUID id string.
- Cache name is `users`.
