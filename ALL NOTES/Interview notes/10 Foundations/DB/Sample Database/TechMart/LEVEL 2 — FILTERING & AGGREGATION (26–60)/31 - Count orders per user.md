---
notion_page_id: 3f5db6aa-17a8-81c4-b81a-f8198d16e5af
---
# 31. Count orders per user

## Query
`sql
SELECT user_id, COUNT(*) AS order_count FROM orders GROUP BY user_id;
`

## What This Does
Counts orders for each user.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Apply filters (WHERE) if present.
3. Group rows if GROUP BY exists.
4. Apply HAVING to filter groups.
5. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Filter]
  B --> C[Group/Aggregate]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
