---
notion_page_id: 3f5db6aa-17a8-811e-90bc-e55ab4c385b1
---
# Shared vs Exclusive Locks

## Summary
Shared locks allow multiple readers. Exclusive locks allow one writer.

## Mermaid
```mermaid
flowchart LR
  A[Shared Lock] --> B[Many Readers]
  C[Exclusive Lock] --> D[Single Writer]
```

## Interview Questions
- Why do reads sometimes block writes?
- How does isolation level affect lock usage?
