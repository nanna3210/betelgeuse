---
notion_page_id: 3f5db6aa-17a8-81fc-9ad1-cb25edeb5d80
---
# volatile

## Summary
Ensures visibility of updates across threads.

## Key Ideas
- no atomicity
- visibility only
- use for flags

## Mini Lab
Use volatile stop flag in a loop.

## Diagram
```mermaid
flowchart LR
  A[Write] --> B[Visible to Readers]
```
