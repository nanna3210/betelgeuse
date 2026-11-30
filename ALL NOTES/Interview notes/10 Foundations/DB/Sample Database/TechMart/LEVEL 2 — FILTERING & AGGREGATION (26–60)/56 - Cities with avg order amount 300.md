---
notion_page_id: 3f5db6aa-17a8-8172-b75f-deef96bf61fc
---
# 56. Cities with avg order amount > 300

## Query
`sql
SELECT u.city, AVG(o.total_amount) AS avg_order_amount FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.city HAVING AVG(o.total_amount) > 300;
`

## What This Does
Filters cities by avg order amount.

## Tables Used
- users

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
