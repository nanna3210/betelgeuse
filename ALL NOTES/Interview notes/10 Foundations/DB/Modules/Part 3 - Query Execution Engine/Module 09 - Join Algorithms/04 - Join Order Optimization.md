---
notion_page_id: 3f5db6aa-17a8-815e-817a-cf9d933a66d3
---
# Join Order Optimization

## Summary
The optimizer chooses join order to minimize intermediate result size. Wrong order can make queries slow.

## Mermaid: Join Order
```mermaid
flowchart LR
  A[Small Table] --> B[Join]
  B --> C[Medium Table]
  C --> D[Join]
  D --> E[Large Table]
```

## Why It Matters
- Joining large tables early creates huge intermediate results.

## Depends On
- Index availability
- Cardinality estimates

## Interview Questions
- Why can optimizer reorder joins?
- How do wrong statistics affect join order?
