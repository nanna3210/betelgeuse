---
notion_page_id: 3f5db6aa-17a8-81be-bcd9-e82b86920271
---
# Parser

## Summary
The parser checks SQL syntax and builds a parse tree (AST).

## What It Does
- Validates grammar
- Identifies tables, columns, functions
- Produces a syntax tree for later stages

## Mermaid: Parser Stage
```mermaid
flowchart LR
  A[SQL Text] --> B[Parser]
  B --> C[Parse Tree]
```

## Mini-Lab
1. Write a correct query and run it.
2. Write a query with syntax error and observe error message.

## Interview Questions
- What happens if SQL syntax is invalid?
- What is a parse tree?
