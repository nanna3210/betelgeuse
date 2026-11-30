---
notion_page_id: 3f5db6aa-17a8-815b-a66b-c17ed876c1f9
---
# Getters and Setters

## Summary
Accessors expose state safely and keep invariants.

## Key Ideas
- validate on set
- compute on get
- avoid leaking mutable fields

## Mini Lab
Add validation to setter (e.g., age >= 0).

## Diagram
```mermaid
flowchart LR
  A[Field] --> B[Setter Validation]
```
