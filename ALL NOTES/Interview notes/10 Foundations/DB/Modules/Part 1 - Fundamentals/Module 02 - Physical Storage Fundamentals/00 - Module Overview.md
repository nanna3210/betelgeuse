---
notion_page_id: 3f5db6aa-17a8-81cf-b4a4-c95bd16b8741
---
# MODULE 2 — Physical Storage Fundamentals

## Summary
This module explains how relational databases store data on disk and in memory. It builds intuition for why indexes, WAL, MVCC, vacuum, and query performance behave the way they do.

## Mental Model: Warehouse to Library
```mermaid
flowchart LR
  A[Warehouse] --> B[Boxes]
  B --> C[Items]
```
- Warehouse = Table file
- Boxes = Pages
- Items = Rows

```mermaid
flowchart LR
  D[Library] --> E[Books]
  E --> F[Pages]
```
- Library = Database
- Books = Table files
- Pages = Database pages

## Why It’s Critical
Everything in database performance depends on physical layout:
- Indexes point to pages
- WAL logs page changes
- MVCC stores row versions in pages
- Vacuum cleans dead rows from pages

## Module Map
```mermaid
flowchart TD
  A[Module 2] --> B[Table = File]
  A --> C[Pages and Blocks]
  A --> D[Page Size]
  A --> E[Row Storage]
  A --> F[Heap Storage]
  A --> G[Clustered Storage]
  A --> H[Disk vs Memory]
  A --> I[Buffer Cache]
  A --> J[I/O Patterns]
  A --> K[Why It Matters]
```

## What You Will Be Able to Explain
- Why a database reads pages not rows
- Why page size affects performance
- Why indexes cause random I/O
- Why caching makes second queries faster

## Lab Starter (Optional)
1. Create a table with 1,000,000 rows.
2. Run a full table scan.
3. Measure first and second query timing.

## Interview Questions
- Why does a DB read pages instead of rows?
- What is the impact of page size on index depth?
- Why is sequential I/O faster than random I/O?
