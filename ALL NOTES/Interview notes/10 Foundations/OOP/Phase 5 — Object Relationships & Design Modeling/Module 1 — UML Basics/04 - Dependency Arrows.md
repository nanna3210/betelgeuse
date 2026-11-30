---
notion_page_id: 3f5db6aa-17a8-813a-b621-c71142886a9c
---
# UML Dependency

## Summary
Shows a class uses another class temporarily.

## Key Ideas
- dashed arrow
- use in method
- weaker than association

## Mini Lab
Show ReportService depends on Formatter.

## Diagram
```mermaid
flowchart LR
  A[Service] -.-> B[Formatter]
```
