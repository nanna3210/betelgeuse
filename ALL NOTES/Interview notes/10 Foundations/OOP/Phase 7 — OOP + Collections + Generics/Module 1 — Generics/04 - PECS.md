---
notion_page_id: 3f5db6aa-17a8-81ce-9521-cbf507304d54
---
# PECS Principle

## Summary
Producer Extends, Consumer Super.

## Key Ideas
- reading use extends
- writing use super
- avoid confusion

## Mini Lab
Copy from List<? extends T> to List<? super T>.

## Diagram
```mermaid
flowchart LR
  A[Producer] --> B[extends]
  C[Consumer] --> D[super]
```
