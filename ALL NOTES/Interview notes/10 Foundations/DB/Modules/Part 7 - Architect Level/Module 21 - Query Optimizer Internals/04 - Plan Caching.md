---
notion_page_id: 3f5db6aa-17a8-817c-91bd-c22868cccc53
---
# Plan Caching

## Summary
Plan caching reuses execution plans to reduce compile time.

## Mermaid
```mermaid
flowchart LR
  A[Query] --> B[Cached Plan]
  B --> C[Execute]
```

## Interview Questions
- Why can plan caching be harmful?
- What is parameter sniffing?
