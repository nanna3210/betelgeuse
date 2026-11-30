---
notion_page_id: 3f5db6aa-17a8-8147-9034-cc50beaf85c7
---
# 74. Get products bought by Delhi users

## Query
`sql
SELECT DISTINCT p.product_id, p.product_name FROM products p JOIN order_items oi ON p.product_id = oi.product_id JOIN orders o ON oi.order_id = o.order_id JOIN users u ON o.user_id = u.user_id WHERE u.city = 'Delhi';
`

## What This Does
Products purchased by Delhi users.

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
