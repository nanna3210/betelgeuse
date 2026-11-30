---
notion_page_id: 3f5db6aa-17a8-819a-bb51-e3a2d6cb5c18
---
# Work Memory

## Summary
Work memory is used for sort, hash, and aggregation operations.

## Mermaid
```mermaid
flowchart LR
  A[Query] --> B[Work Memory]
  B --> C[Sort/Hash]
```

## Interview Questions
- What happens if work memory is too small?
- How does work memory affect hash joins?
