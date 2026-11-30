---
notion_page_id: 3f5db6aa-17a8-813b-b8e4-dbafcc66912d
---
# 112. Products priced above average price

## Query
`sql
SELECT * FROM products WHERE price > (SELECT AVG(price) FROM products);
`

## What This Does
Products above average price.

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
