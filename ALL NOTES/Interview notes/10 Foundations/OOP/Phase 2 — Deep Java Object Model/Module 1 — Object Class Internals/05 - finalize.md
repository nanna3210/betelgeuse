---
notion_page_id: 3f5db6aa-17a8-81a6-91c7-ff6b61ac9d15
---
# finalize() (Deprecated)

## Summary
Was used for cleanup but is unreliable and deprecated.

## Key Ideas
- not guaranteed
- use try-with-resources
- AutoCloseable

## Mini Lab
Create AutoCloseable resource instead of finalize.

## Diagram
```mermaid
flowchart LR
  A[finalize] --> B[deprecated]
```
