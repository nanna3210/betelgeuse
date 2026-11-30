---
notion_page_id: 3f5db6aa-17a8-8149-9471-d2372111c0b9
---
# Instance vs Reference

## Summary
A reference is a variable pointing to an object; multiple references can point to the same instance.

## Key Ideas
- Reference is not the object
- Assignment copies reference
- Aliasing matters

## Mini Lab
Assign u1 to u2; mutate via u2 and observe u1.

## Diagram
```mermaid
flowchart LR
  A[ref u1] --> B[(User instance)]
  C[ref u2] --> B
```
