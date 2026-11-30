---
notion_page_id: 3f5db6aa-17a8-81df-b0f1-d6e951032a84
---
# Checkpoints

## Summary
Checkpoints mark a consistent point on disk, reducing recovery time.

## Mermaid
```mermaid
flowchart LR
  A[WAL Stream] --> B[Checkpoint]
  B --> C[Start Recovery Here]
```

## Interview Questions
- Why do checkpoints improve recovery?
- What happens if checkpoints are too frequent?
