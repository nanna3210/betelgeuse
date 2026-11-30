---
notion_page_id: 3f5db6aa-17a8-81c6-9455-f5b989e65431
---
# Logical Replication

## Summary
Logical replication copies logical changes (INSERT/UPDATE/DELETE) instead of raw pages.

## Mermaid
```mermaid
flowchart LR
  A[Logical Changes] --> B[Subscriber]
```

## Interview Questions
- Why is logical replication more flexible?
- What is the overhead compared to physical?
