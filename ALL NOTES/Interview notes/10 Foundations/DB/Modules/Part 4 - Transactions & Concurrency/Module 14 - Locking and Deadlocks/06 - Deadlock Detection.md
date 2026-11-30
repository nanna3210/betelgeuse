---
notion_page_id: 3f5db6aa-17a8-8170-8ec3-fb0aee352f2e
---
# Deadlock Detection

## Summary
The database detects deadlocks by building a wait-for graph and breaking cycles.

## Mermaid
```mermaid
flowchart LR
  A[Build Wait-For Graph] --> B[Detect Cycle]
  B --> C[Abort One Transaction]
```

## Interview Questions
- How does the DB choose which transaction to kill?
- How can you avoid deadlocks in application design?
