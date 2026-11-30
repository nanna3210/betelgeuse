---
notion_page_id: 3f5db6aa-17a8-8111-a6d7-d3fce8a3a23b
---
# 62. Get order with user email

## Query
`sql
SELECT o.order_id, u.email FROM orders o JOIN users u ON o.user_id = u.user_id;
`

## What This Does
Shows each order with user email.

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
