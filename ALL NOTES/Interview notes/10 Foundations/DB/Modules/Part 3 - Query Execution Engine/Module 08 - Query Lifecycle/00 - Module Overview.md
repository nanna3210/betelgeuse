---
notion_page_id: 3f5db6aa-17a8-81b2-b485-c5a8eb1db1f9
---
# Module 08 — Query Lifecycle

## Summary
This module explains how a SQL query flows through the database system: parser, rewrite engine, optimizer, execution engine, and storage engine.

## Enables
- Execution plan understanding
- Join internals

## Module Map
```mermaid
flowchart LR
  A[SQL Query] --> B[Parser]
  B --> C[Rewrite Engine]
  C --> D[Optimizer]
  D --> E[Execution Engine]
  E --> F[Storage Engine]
```
