---
notion_page_id: 3f5db6aa-17a8-81ad-a7d5-ed7caee0bfde
---
# Module 13 — MVCC Internals

## Summary
This module explains how MVCC works: versioning, snapshots, visibility rules, and vacuum cleanup.

## Depends On
- Storage
- Isolation levels

## Module Map
```mermaid
flowchart TD
  A[Module 13] --> B[Versioning]
  A --> C[Snapshot]
  A --> D[xmin/xmax]
  A --> E[Visibility Rules]
  A --> F[Vacuum]
```
