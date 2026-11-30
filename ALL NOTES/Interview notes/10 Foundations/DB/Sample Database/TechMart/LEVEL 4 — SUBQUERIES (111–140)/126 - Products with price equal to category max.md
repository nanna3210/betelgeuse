---
notion_page_id: 3f5db6aa-17a8-8125-85eb-c2b403df0144
---
# 126. Products with price equal to category max

## Query
`sql
SELECT p.product_id, p.product_name FROM products p WHERE p.price = (SELECT MAX(price) FROM products WHERE category = p.category);
`

## What This Does
Most expensive per category.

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
