---
notion_page_id: 3f5db6aa-17a8-812c-b10a-ff76cf8601a3
---
# Memory Model Basics

## Summary
Objects live on heap; references live on stack (or registers).

## Key Ideas
- Heap stores objects
- Stack stores method frames
- GC reclaims unused objects

## Mini Lab
Create a method that allocates objects and returns; observe GC eligibility.

## Diagram
```mermaid
flowchart TD
  A[Stack Frame] --> B[References]
  B --> C[Heap Objects]
```
