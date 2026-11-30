---
notion_page_id: 3f5db6aa-17a8-81ca-a1ae-d848dbbe88b3
---
# Defensive Copying

## Summary
Prevent external mutation by copying mutable inputs/outputs.

## Key Ideas
- copy in constructor
- copy in getter
- prefer unmodifiable views

## Mini Lab
Store a List in constructor and return a copy in getter.

## Diagram
```mermaid
flowchart LR
  A[Input List] --> B[Copy Stored]
```
