---
notion_page_id: 3f5db6aa-17a8-8182-9804-d38df0984dbe
---
# Cache Annotations In Code

File:
- `C:\Users\Sai\Desktop\WORK\nanna studying\coding\user-management-springboot\src\main\java\com\nanna\usermanagement\user\UserService.java`

What happens:
- First call to `getById` loads from DB and stores in Redis.
- Second call to `getById` returns from Redis (no DB hit).
- `update` writes the new value into cache.
- `delete` removes the cached user.

How to observe:
- Enable SQL logs (already on) and call GET twice.
- First call shows SQL in logs, second call does not.

Note:
- We later switch to manual Redis caching for the `users` cache to add TTL jitter.
- The annotations are still important to understand, but jitter needs per-entry TTL control.
