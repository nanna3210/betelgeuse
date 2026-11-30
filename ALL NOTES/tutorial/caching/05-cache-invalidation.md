---
notion_page_id: 3f5db6aa-17a8-8108-b6c7-d1a36bf581e0
---
# Cache Invalidation Rules

Why invalidation matters:
- Cache can become stale if data changes.

Rules we apply:
- On update, replace the cached entry with fresh data.
- On delete, remove the cached entry.
- TTL of 5 minutes ensures old data expires even if not updated.

Tradeoffs:
- Short TTL means more DB reads.
- Long TTL means more stale risk.
