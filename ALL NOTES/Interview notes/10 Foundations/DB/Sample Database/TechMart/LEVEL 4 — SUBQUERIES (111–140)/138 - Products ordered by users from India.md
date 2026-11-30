---
notion_page_id: 3f5db6aa-17a8-8197-b2cd-e9af91092a75
---
# 138. Products ordered by users from India

## Query
`sql
SELECT DISTINCT p.product_id, p.product_name FROM products p WHERE p.product_id IN (SELECT oi.product_id FROM order_items oi JOIN orders o ON oi.order_id = o.order_id JOIN users u ON o.user_id = u.user_id WHERE u.country = 'India');
`

## What This Does
Products ordered by India users.

## Tables Used
- products

## Step-by-Step (Logical)
1. Run the subquery to get comparison values.
2. Use subquery results to filter outer query.
3. Return matching rows.

## Mermaid Flow
`mermaid
flowchart LR
  A[Subquery] --> B[Filter Outer Query]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
