---
notion_page_id: 3f5db6aa-17a8-81c9-afd3-d6755a663527
---
# 131. Products in categories with more than 3 products

## Query
`sql
SELECT p.product_id, p.product_name FROM products p WHERE p.category IN (SELECT category FROM products GROUP BY category HAVING COUNT(*) > 3);
`

## What This Does
Products in big categories.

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
