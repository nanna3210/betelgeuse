---
notion_page_id: 3f5db6aa-17a8-8177-9c94-d31d0bf039b7
---
# Cost-Based Optimization

## Summary
The optimizer evaluates multiple plans and chooses the lowest estimated cost.

## Mermaid
```mermaid
flowchart LR
  A[Plan A Cost 100] --> C[Choose]
  B[Plan B Cost 40] --> C
  C --> D[Plan B]
```

## Interview Questions
- Why is cost not equal to time?
- How does cost affect join selection?
