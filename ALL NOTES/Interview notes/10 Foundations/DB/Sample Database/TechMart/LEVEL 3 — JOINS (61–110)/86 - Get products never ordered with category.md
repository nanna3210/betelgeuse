---
notion_page_id: 3f5db6aa-17a8-8114-b391-d91bdf8f7bb9
---
# 86. Get products never ordered with category

## Query
`sql
SELECT p.product_id, p.product_name, p.category FROM products p LEFT JOIN order_items oi ON p.product_id = oi.product_id WHERE oi.product_id IS NULL;
`

## What This Does
Products never ordered.

## Tables Used
- products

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
