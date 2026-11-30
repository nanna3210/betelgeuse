---
notion_page_id: 3f5db6aa-17a8-8180-89b8-cd51c801642e
---
# Redis Configuration

Files:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\pom.xml`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\resources\application.yml`
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\common\RedisCacheConfig.java`

pom.xml changes:
- Added `spring-boot-starter-cache` for caching annotations.
- Added `spring-boot-starter-data-redis` for Redis support.

application.yml changes:
- `spring.cache.type: redis` tells Spring to use Redis for cache.
- `spring.data.redis.host/port` points to local Redis.
- `timeout` avoids hanging if Redis is down.

RedisCacheConfig.java explanation:
- Sets a default TTL of 5 minutes for cache entries.
- Uses JSON serialization for cache values.
- Registers JavaTimeModule so `Instant` can be serialized.
- Enables default typing so Redis can restore `UserEntity` instead of a generic map.
- Provides a `RedisTemplate` for manual caching with per-entry TTL.

How to start Redis quickly (Docker):
`docker run --name redis-cache -p 6379:6379 -d redis`
