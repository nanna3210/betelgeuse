---
notion_page_id: 3f5db6aa-17a8-8164-8a6d-c020d4bbe71d
---
# Interface Segregation Principle (ISP)

## Summary
Prefer many small interfaces over one fat interface.

## Key Ideas
- avoid unused methods
- role-based interfaces
- clean implementations

## Mini Lab
Split Printer into Print, Scan, Fax interfaces.

## Diagram
```mermaid
flowchart LR
  A[Fat Interface] --> B[Small Interfaces]
```
