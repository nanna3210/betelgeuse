---
notion_page_id: 3f5db6aa-17a8-8190-954e-f0316540e069
---
# Abstract vs Interface

## Summary
Use interface for contracts, abstract for shared state/logic.

## Key Ideas
- multiple inheritance via interface
- abstract can have fields
- default methods in interface

## Mini Lab
Design Shape interface and AbstractShape with common fields.

## Diagram
```mermaid
flowchart LR
  A[Interface] --> B[Implementations]
  C[Abstract] --> D[Subclass]
```
