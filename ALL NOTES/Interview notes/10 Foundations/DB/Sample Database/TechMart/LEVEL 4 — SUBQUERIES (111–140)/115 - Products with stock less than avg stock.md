---
notion_page_id: 3f5db6aa-17a8-81c2-a984-e5f410b29fe0
---
# 115. Products with stock less than avg stock

## Query
`sql
SELECT * FROM products WHERE stock < (SELECT AVG(stock) FROM products);
`

## What This Does
Products below average stock.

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
