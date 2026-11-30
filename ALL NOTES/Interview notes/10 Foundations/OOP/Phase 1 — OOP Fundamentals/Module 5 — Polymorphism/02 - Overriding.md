---
notion_page_id: 3f5db6aa-17a8-8148-88b0-db5b6c768be5
---
# Runtime Polymorphism (Overriding)

## Summary
Method call resolved at runtime by actual object type.

## Key Ideas
- dynamic dispatch
- base ref, child object
- virtual methods

## Mini Lab
Use Animal a = new Dog(); a.sound();

## Diagram
```mermaid
flowchart LR
  A[Base ref] --> B[Child method invoked]
```
