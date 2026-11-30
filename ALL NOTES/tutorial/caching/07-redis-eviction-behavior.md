---
notion_page_id: 3f5db6aa-17a8-8111-871d-d3453fd1adf5
---
# Redis Eviction Behavior

Goal: understand what happens when Redis reaches its memory limit.

**Eviction summary**
- When `maxmemory` is reached, Redis evicts keys based on the configured policy.
- With `allkeys-lru`, Redis removes the least recently used keys first.

**Why this matters**
- Hot data stays in cache longer.
- Cold data is removed first, so cache usefulness stays high.

**Mermaid Diagram: Eviction Over Time**
```mermaid
timeline
  title Redis Eviction With allkeys-lru
  T0 : Cache begins empty
  T1 : Many keys added, memory grows
  T2 : maxmemory reached
  T3 : Least recently used keys evicted
  T4 : Hot keys stay, cold keys removed
  T5 : New keys added, cycle repeats
```

**Practical check**
- Use `INFO memory` to confirm `maxmemory_human` and `used_memory_human`.
- Change traffic patterns and observe eviction counts (optional advanced step).
