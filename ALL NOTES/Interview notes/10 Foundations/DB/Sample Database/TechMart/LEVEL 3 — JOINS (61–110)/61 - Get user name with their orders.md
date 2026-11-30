---
notion_page_id: 3f5db6aa-17a8-8150-986a-c4df74f6fe69
---
# 61. Get user name with their orders

## Query
`sql
SELECT u.full_name, o.order_id, o.order_date FROM users u JOIN orders o ON u.user_id = o.user_id;
`

## What This Does
Shows each user with their orders.

## Tables Used
- users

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
