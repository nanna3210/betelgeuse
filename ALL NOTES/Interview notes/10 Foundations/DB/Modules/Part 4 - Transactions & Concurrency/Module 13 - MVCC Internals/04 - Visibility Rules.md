---
notion_page_id: 3f5db6aa-17a8-8158-bd0d-fd8f346e57ee
---
# Visibility Rules

## Summary
Visibility rules decide which row version a transaction can see based on snapshot and xmin/xmax.

## Mermaid: Visibility
```mermaid
flowchart LR
  A[Snapshot] --> B[Check xmin/xmax]
  B --> C[Visible or Invisible]
```

## Interview Questions
- Why can two transactions see different versions of a row?
- How does visibility prevent dirty reads?
