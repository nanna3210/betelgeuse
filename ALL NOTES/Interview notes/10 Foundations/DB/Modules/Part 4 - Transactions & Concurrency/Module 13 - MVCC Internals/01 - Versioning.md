---
notion_page_id: 3f5db6aa-17a8-814c-b858-d1d395956548
---
# Versioning

## Summary
MVCC keeps multiple versions of a row instead of overwriting in place.

## Mermaid: Row Versions
```mermaid
flowchart LR
  A[Row v1] --> B[Row v2]
  B --> C[Row v3]
```

## Why It Matters
- Readers do not block writers
- Writers create new versions

## Interview Questions
- Why does MVCC increase storage usage?
- How does versioning improve concurrency?
