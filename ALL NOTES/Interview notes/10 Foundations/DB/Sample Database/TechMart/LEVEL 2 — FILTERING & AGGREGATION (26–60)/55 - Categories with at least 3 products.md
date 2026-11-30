---
notion_page_id: 3f5db6aa-17a8-81c7-9aa7-da6a243f71ea
---
# 55. Categories with at least 3 products

## Query
`sql
SELECT category, COUNT(*) AS product_count FROM products GROUP BY category HAVING COUNT(*) >= 3;
`

## What This Does
Filters categories by product count.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Apply filters (WHERE) if present.
3. Group rows if GROUP BY exists.
4. Apply HAVING to filter groups.
5. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Filter]
  B --> C[Group/Aggregate]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
