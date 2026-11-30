---
notion_page_id: 3f5db6aa-17a8-81f7-8558-cd63a8800cd8
---
# Open Closed Principle (OCP)

## Summary
Open for extension, closed for modification.

## Key Ideas
- use interfaces
- strategy pattern
- avoid if-else growth

## Mini Lab
Add new discount type without changing Checkout.

## Diagram
```mermaid
flowchart LR
  A[Base] --> B[New Extension]
```
