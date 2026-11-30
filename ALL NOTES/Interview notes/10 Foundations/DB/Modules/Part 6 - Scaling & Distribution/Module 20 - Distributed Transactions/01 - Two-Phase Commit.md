---
notion_page_id: 3f5db6aa-17a8-8184-b3fe-ef9d8f02a68a
---
# Two-Phase Commit (2PC)

## Summary
2PC coordinates multiple participants to commit or rollback together.

## Mermaid
```mermaid
sequenceDiagram
  participant Coord
  participant A
  participant B
  Coord->>A: Prepare
  Coord->>B: Prepare
  A-->>Coord: Yes
  B-->>Coord: Yes
  Coord->>A: Commit
  Coord->>B: Commit
```

## Interview Questions
- Why can 2PC block?
- What happens if coordinator fails?
