---
notion_page_id: 3f5db6aa-17a8-81ad-9845-f2cf552abff3
---
# Stack vs Heap

## Summary
Stack is fast and scoped to method calls; heap is dynamic and GC-managed.

## Key Ideas
- Stack = LIFO frames
- Heap = object storage
- Stack size limited

## Mini Lab
Create deep recursion and observe stack overflow risk.

## Diagram
```mermaid
flowchart TD
  A[Stack] --> B[Frames]
  C[Heap] --> D[Objects]
```
