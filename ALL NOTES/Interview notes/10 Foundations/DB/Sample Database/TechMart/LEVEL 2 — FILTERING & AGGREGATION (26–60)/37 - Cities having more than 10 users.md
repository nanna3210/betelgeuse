---
notion_page_id: 3f5db6aa-17a8-819d-9d1d-d1b8964107f0
---
# 37. Cities having more than 10 users

## Query
`sql
SELECT city, COUNT(*) AS user_count FROM users GROUP BY city HAVING COUNT(*) > 10;
`

## What This Does
Shows cities with more than 10 users.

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
