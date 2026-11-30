---
notion_page_id: 3f5db6aa-17a8-81ff-be31-fa39b5bb0e57
---
# Page / Block Concept

## Summary
Databases read and write data in fixed-size pages (blocks). A page is the smallest I/O unit.

## Real Structure
A table file is divided into pages. Each page holds multiple rows plus metadata.

```mermaid
flowchart TD
  A[Table File] --> B[Page 1]
  A --> C[Page 2]
  A --> D[Page N]
  B --> E[Rows]
```

## Mental Model - Photo Album
- Album = table file
- Page in album = database page
- Photos = rows

You do not remove one photo without opening the page.

## What Is a Page?
A page is a fixed-size chunk of storage. Typical sizes:
- 8KB (PostgreSQL)
- 16KB (MySQL InnoDB)

The engine reads or writes entire pages, not single rows.

## What Happens During a SELECT?
Example:
```sql
SELECT * FROM users WHERE user_id = 10;
```

Dry run:
1. Find page that might contain the row using index.
2. Read that page into memory.
3. Extract row from page.

```mermaid
flowchart LR
  A[Query] --> B[Index Lookup]
  B --> C[Page Read]
  C --> D[Row Extract]
  D --> E[Result]
```

## Why Pages Matter
- Index entries point to pages.
- MVCC stores multiple row versions inside pages.
- Page splits happen when a page is full.

## Lab Exercise
1. Create a table with many rows.
2. Run `EXPLAIN` on a query.
3. Observe whether the plan shows a scan or index lookup.

## Interview Questions
- Why does the DB read pages instead of rows?
- What happens when a page is full?
- How do indexes point to rows?
