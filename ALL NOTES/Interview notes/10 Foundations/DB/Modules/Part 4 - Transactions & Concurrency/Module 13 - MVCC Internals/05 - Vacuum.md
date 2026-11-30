---
notion_page_id: 3f5db6aa-17a8-813b-b6a0-dc9144ca0aaf
---
# Vacuum

## Summary
Vacuum cleans up old, dead row versions so storage doesn’t grow forever.

## Mermaid: Cleanup
```mermaid
flowchart LR
  A[Dead Versions] --> B[Vacuum]
  B --> C[Free Space Reclaimed]
```

## Interview Questions
- Why is vacuum required in MVCC systems?
- What happens if vacuum is not run?
