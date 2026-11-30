---
notion_page_id: 3f5db6aa-17a8-8121-b056-f9fa95d69f60
---
# Incremental Backup

## Summary
Incremental backups capture only changes since the last backup.

## Mermaid
```mermaid
flowchart LR
  A[Full Backup] --> B[Incremental 1]
  B --> C[Incremental 2]
```

## Pros
- Smaller size
- Faster

## Cons
- Restore requires base + all increments

## Interview Questions
- Why are incremental backups faster?
- What is the restore risk with many increments?
