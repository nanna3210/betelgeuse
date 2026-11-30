---
notion_page_id: 3f5db6aa-17a8-817c-9337-f14ce040700d
---
# Type Erasure

## Summary
Generic types are erased at runtime.

## Key Ideas
- no runtime type info
- bridge methods
- limits reflection

## Mini Lab
Show List<String> and List<Integer> are same class at runtime.

## Diagram
```mermaid
flowchart LR
  A[Compile-time types] --> B[Erased runtime]
```
