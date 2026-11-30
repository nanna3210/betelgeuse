---
notion_page_id: 3f5db6aa-17a8-81a6-938d-e81524604715
---
# Garbage Collection Basics

## Summary
GC reclaims unreachable objects automatically.

## Key Ideas
- mark & sweep
- generational GC
- no manual free

## Mini Lab
Create large objects in a method, then return.

## Diagram
```mermaid
flowchart LR
  A[Reachable] --> B[Unreachable] --> C[GC]
```
