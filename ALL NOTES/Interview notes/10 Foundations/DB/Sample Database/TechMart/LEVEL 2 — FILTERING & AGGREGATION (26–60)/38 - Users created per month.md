---
notion_page_id: 3f5db6aa-17a8-81ce-841a-ddfc915a302f
---
# 38. Users created per month

## Query
`sql
SELECT DATE_FORMAT(created_at, '%Y-%m') AS ym, COUNT(*) AS user_count FROM users GROUP BY ym ORDER BY ym;
`

## What This Does
Counts users created each month.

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
