---
notion_page_id: 3f5db6aa-17a8-814c-be75-e3ecc650be38
---
# Caching With Redis (Overview)

Goal: add Redis caching to the user management app and learn when cache hits happen.

Project code:
`C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot`

Modules:
- 01-redis-basics.md
- 02-spring-cache-abstraction.md
- 03-redis-config.md
- 04-cache-annotations.md
- 05-cache-invalidation.md
- 06-redis-memory-and-limits.md
- 07-redis-eviction-behavior.md
- 08-ttl-and-cache-stampede.md
- 09-ttl-jitter-implementation.md

Run order:
1. Start Redis
2. Run the Spring Boot app
3. Call GET `/api/users/{id}` twice to see cache hit behavior
