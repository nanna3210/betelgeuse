---
notion_page_id: 3f5db6aa-17a8-81c7-a35b-df5eb77434be
---
# Row Storage

## Summary
Row storage keeps all columns of a row together. It is ideal for OLTP workloads.

## Visual
```mermaid
flowchart TD
  A[Row] --> B[col1]
  A --> C[col2]
  A --> D[col3]
```

## Why It Matters
- Fetching a full row is fast.
- Updating a row touches a single page.

## What Happens During SELECT
Example:
```sql
SELECT * FROM orders WHERE order_id = 3;
```

Dry run:
1. Find the page via index.
2. Read the page.
3. Return all columns for the row.

```mermaid
flowchart LR
  A[Index Lookup] --> B[Page Read]
  B --> C[Row Data Returned]
```

## Row Storage vs Column Storage
Row storage:
- Good for point lookups and updates.
Column storage:
- Good for analytics on a few columns.

## Lab Exercise
1. Create a wide table with many columns.
2. Compare query that reads all columns vs only one column.
3. Note that full row is still read from page.

## Interview Questions
- Why is row storage good for OLTP?
- Why is column storage good for analytics?
