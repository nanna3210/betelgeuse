---
notion_page_id: 3f5db6aa-17a8-8194-8a4d-ca7bd9f3024f
---
# 172. Calculate customer lifetime value

## Query
`sql
SELECT u.user_id, u.full_name, SUM(o.total_amount) AS lifetime_value FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Total spend per customer.

## Tables Used
- users

## Step-by-Step (Logical)
1. Prepare intermediate aggregates/joins.
2. Apply analytic/window logic if present.
3. Filter and return final results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Tables] --> B[Join/Aggregate]
  B --> C[Window/Filter]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
