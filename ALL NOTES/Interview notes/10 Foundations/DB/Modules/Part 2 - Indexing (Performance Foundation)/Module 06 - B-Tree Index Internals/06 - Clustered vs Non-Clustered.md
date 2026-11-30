---
notion_page_id: 3f5db6aa-17a8-81da-9639-f088568d68e0
---
# Clustered vs Non-Clustered

## Summary
Clustered indexes store table rows in the leaf nodes. Non-clustered indexes store pointers to rows.

## Mermaid: Clustered vs Non-Clustered
```mermaid
flowchart LR
  A[Clustered Index] --> B[Leaf = Row Data]
  C[Non-Clustered Index] --> D[Leaf = Row Pointer]
```

## Why It Matters
- Clustered indexes are faster for range scans
- Non-clustered indexes require extra lookup

## Interview Questions
- Why can a table have only one clustered index?
- Why are range scans faster on clustered indexes?
