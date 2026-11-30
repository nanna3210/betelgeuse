---
notion_page_id: 3f5db6aa-17a8-817b-b55c-f25bf4101aae
---
# 69. Get orders placed by users from India

## Query
`sql
SELECT o.order_id, u.full_name FROM orders o JOIN users u ON o.user_id = u.user_id WHERE u.country = 'India';
`

## What This Does
Orders by Indian users.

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
