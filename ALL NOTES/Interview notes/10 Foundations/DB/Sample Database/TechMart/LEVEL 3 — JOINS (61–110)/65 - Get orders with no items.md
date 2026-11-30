---
notion_page_id: 3f5db6aa-17a8-819d-8e18-d427d25460e4
---
# 65. Get orders with no items

## Query
`sql
SELECT o.order_id FROM orders o LEFT JOIN order_items oi ON o.order_id = oi.order_id WHERE oi.order_id IS NULL;
`

## What This Does
Finds orders without items.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Join rows using the join keys.
3. Apply filters if present.
4. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Join]
  B --> C[Filter/Project]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
