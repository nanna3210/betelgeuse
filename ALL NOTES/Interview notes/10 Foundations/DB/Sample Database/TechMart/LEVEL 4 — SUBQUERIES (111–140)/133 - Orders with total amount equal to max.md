---
notion_page_id: 3f5db6aa-17a8-81de-a226-f72828e1edd2
---
# 133. Orders with total amount equal to max

## Query
`sql
SELECT * FROM orders WHERE total_amount = (SELECT MAX(total_amount) FROM orders);
`

## What This Does
Largest orders.

## Tables Used
- orders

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
