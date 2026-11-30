---
notion_page_id: 3f5db6aa-17a8-81af-9c34-cd74c5a2c239
---
# Logical Backup

## Summary
Logical backups export data as SQL (e.g., INSERT statements).

## Mermaid
```mermaid
flowchart LR
  A[Database] --> B[SQL Dump]
```

## Pros
- Portable across versions

## Cons
- Slower to restore

## Interview Questions
- When is logical backup preferred?
- Why is it slower?
