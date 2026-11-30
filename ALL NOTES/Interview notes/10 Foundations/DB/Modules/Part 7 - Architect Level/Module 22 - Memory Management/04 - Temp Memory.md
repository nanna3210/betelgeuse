---
notion_page_id: 3f5db6aa-17a8-8179-823c-f2ec631352d8
---
# Temp Memory

## Summary
Temp memory is used for intermediate results and spills to disk if exceeded.

## Mermaid
```mermaid
flowchart LR
  A[Temp Data] --> B[Memory]
  B --> C[Disk Spill]
```

## Interview Questions
- Why do temp files slow queries?
- How can you reduce spills?
