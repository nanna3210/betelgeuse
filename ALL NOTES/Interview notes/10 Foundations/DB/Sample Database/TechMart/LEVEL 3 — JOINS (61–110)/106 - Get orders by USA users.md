---
notion_page_id: 3f5db6aa-17a8-81ee-8a35-fc00b16e0612
---
# 106. Get orders by USA users

## Query
`sql
SELECT o.order_id, u.full_name FROM orders o JOIN users u ON o.user_id = u.user_id WHERE u.country = 'USA';
`

## What This Does
Orders by USA users.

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
