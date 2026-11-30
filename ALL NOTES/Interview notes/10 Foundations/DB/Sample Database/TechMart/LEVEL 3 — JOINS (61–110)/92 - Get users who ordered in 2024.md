---
notion_page_id: 3f5db6aa-17a8-81f2-b83b-c3695a496fa4
---
# 92. Get users who ordered in 2024

## Query
`sql
SELECT DISTINCT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE o.order_date >= '2024-01-01' AND o.order_date < '2025-01-01';
`

## What This Does
Users with orders in 2024.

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
