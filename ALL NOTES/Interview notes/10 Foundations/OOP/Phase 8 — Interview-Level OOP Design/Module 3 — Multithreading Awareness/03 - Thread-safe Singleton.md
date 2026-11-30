---
notion_page_id: 3f5db6aa-17a8-8172-ab04-da1ac198309e
---
# Thread-safe Singleton

## Summary
Ensure single instance in multithreaded context.

## Key Ideas
- double-check locking
- static holder
- enum singleton

## Mini Lab
Implement singleton with static inner holder.

## Diagram
```mermaid
flowchart LR
  A[Class Load] --> B[Instance]
```
