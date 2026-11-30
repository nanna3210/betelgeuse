---
notion_page_id: 3f5db6aa-17a8-812f-b0f6-cde759f6b73c
---
# 50. Find top 5 products by quantity sold

## Query
`sql
SELECT product_id, SUM(quantity) AS total_qty FROM order_items GROUP BY product_id ORDER BY total_qty DESC LIMIT 5;
`

## What This Does
Top 5 products by quantity.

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
