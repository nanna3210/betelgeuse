---
notion_page_id: 3f5db6aa-17a8-81ab-ac77-ed0808d95032
---
# Disk vs Memory

## Summary
Disk is durable but slow. Memory is fast but volatile. Databases combine both.

## Visual
```mermaid
flowchart TD
  A[Memory] --> B[Fast, Volatile]
  C[Disk] --> D[Durable, Slow]
```

## Why It Matters
- Queries hit buffer cache first.
- Disk I/O is the main performance bottleneck.

## Dry Run Example
Query path:
1. Check buffer cache.
2. If miss, read from disk.
3. Store page in cache.

```mermaid
flowchart LR
  A[Query] --> B[Buffer Cache]
  B -->|Hit| C[Return Page]
  B -->|Miss| D[Disk Read]
  D --> B
```

## Interview Questions
- Why is cache so critical in DBs?
- What happens if working set does not fit in memory?
