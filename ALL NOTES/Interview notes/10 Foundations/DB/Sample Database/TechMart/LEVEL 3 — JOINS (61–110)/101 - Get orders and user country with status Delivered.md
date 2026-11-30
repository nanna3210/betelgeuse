---
notion_page_id: 3f5db6aa-17a8-81e4-b656-cbdb99c60e7c
---
# 101. Get orders and user country with status Delivered

## Query
`sql
SELECT o.order_id, u.country FROM orders o JOIN users u ON o.user_id = u.user_id WHERE o.status = 'Delivered';
`

## What This Does
Delivered orders by country.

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
