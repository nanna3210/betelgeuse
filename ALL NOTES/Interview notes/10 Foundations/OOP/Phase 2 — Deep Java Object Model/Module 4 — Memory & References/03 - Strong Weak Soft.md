---
notion_page_id: 3f5db6aa-17a8-8161-bc2d-f067e56b567a
---
# Strong, Weak, Soft References

## Summary
Reference types control GC reachability.

## Key Ideas
- strong prevents GC
- weak allows GC
- soft for caches

## Mini Lab
Use WeakReference and observe collection.

## Diagram
```mermaid
flowchart LR
  A[Strong] --> B[GC blocked]
  C[Weak] --> D[GC allowed]
```
