---
notion_page_id: 3f5db6aa-17a8-81a8-98c4-f3578db29f85
---
# Lock Contention

## Summary
Lock contention happens when many transactions wait on the same locks.

## Mermaid
```mermaid
flowchart LR
  A[Many Writers] --> B[Lock Waits]
  B --> C[Slow Throughput]
```

## Interview Questions
- How do you reduce lock contention?
- Why do long transactions cause issues?
