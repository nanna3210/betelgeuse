---
notion_page_id: 3f5db6aa-17a8-811a-97dd-faf3075563dd
---
# Conflict Handling

## Summary
In multi-writer or logical replication, conflicts can occur when two nodes change the same row.

## Mermaid
```mermaid
flowchart LR
  A[Node A Update] --> C[Conflict]
  B[Node B Update] --> C
  C --> D[Resolution Rule]
```

## Interview Questions
- How do systems resolve conflicts?
- Why does single-writer avoid conflicts?
