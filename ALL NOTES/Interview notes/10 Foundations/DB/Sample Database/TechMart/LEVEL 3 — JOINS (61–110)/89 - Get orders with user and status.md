---
notion_page_id: 3f5db6aa-17a8-8189-a62b-f4763a26e2c6
---
# 89. Get orders with user and status

## Query
`sql
SELECT o.order_id, u.full_name, o.status FROM orders o JOIN users u ON o.user_id = u.user_id;
`

## What This Does
Orders with user and status.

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
