---
notion_page_id: 3f5db6aa-17a8-8154-9dac-c04d6a19dee4
---
# 58. Products with total quantity sold > 2

## Query
`sql
SELECT product_id, SUM(quantity) AS total_qty FROM order_items GROUP BY product_id HAVING SUM(quantity) > 2;
`

## What This Does
Filters products by total quantity sold.

## Tables Used
- order_items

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
