---
notion_page_id: 3f5db6aa-17a8-81e4-98a7-c4bce0c3f4b4
---
# 46. Count products with stock = 0

## Query
`sql
SELECT COUNT(*) AS out_of_stock FROM products WHERE stock = 0;
`

## What This Does
Counts products out of stock.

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
