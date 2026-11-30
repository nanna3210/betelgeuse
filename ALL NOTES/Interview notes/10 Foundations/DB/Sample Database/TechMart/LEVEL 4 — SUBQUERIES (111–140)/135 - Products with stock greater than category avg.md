---
notion_page_id: 3f5db6aa-17a8-819f-bb98-d3a65e9a4ee9
---
# 135. Products with stock greater than category avg

## Query
`sql
SELECT p.product_id, p.product_name FROM products p WHERE p.stock > (SELECT AVG(stock) FROM products WHERE category = p.category);
`

## What This Does
Products above category stock avg.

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
