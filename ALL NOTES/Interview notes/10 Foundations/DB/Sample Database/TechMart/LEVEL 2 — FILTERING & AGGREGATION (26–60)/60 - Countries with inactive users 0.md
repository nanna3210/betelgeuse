---
notion_page_id: 3f5db6aa-17a8-81b8-9c60-eb20b9f54804
---
# 60. Countries with inactive users > 0

## Query
`sql
SELECT country, SUM(CASE WHEN is_active = FALSE THEN 1 ELSE 0 END) AS inactive_count FROM users GROUP BY country HAVING SUM(CASE WHEN is_active = FALSE THEN 1 ELSE 0 END) > 0;
`

## What This Does
Finds countries with inactive users.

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
