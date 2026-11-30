---
notion_page_id: 3f5db6aa-17a8-8132-80a4-dff259f844a2
---
# Buffer Cache

## Summary
Buffer cache stores database pages in memory to avoid repeated disk reads.

## How It Works
- Cache hit: page already in memory, fast.
- Cache miss: read from disk and store in cache.

```mermaid
flowchart LR
  A[Query] --> B[Buffer Cache]
  B -->|Hit| C[Return Page]
  B -->|Miss| D[Disk Read]
  D --> B
```

## Dirty Pages
When data is updated:
- Page is marked dirty.
- Flushed to disk later.

```mermaid
flowchart LR
  A[Update Row] --> B[Dirty Page]
  B --> C[Flush to Disk]
```

## Lab Exercise
1. Run a query twice and compare timing.
2. Force cache drop if your DB allows, then rerun.

## Interview Questions
- What is a dirty page?
- Why is write-back used?
