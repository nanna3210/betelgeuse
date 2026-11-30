---
notion_page_id: 3f5db6aa-17a8-81ba-857d-d13843d3a23e
---
# Spring Cache Abstraction

Spring provides annotations to declare caching without manual Redis code.

Key annotations used:
- `@Cacheable` caches method results on first call.
- `@CachePut` updates the cache when data changes.
- `@CacheEvict` removes cache entries when data is deleted.

Where we use them:
- `UserService.getById` uses `@Cacheable`.
- `UserService.update` uses `@CachePut`.
- `UserService.delete` uses `@CacheEvict`.
