---
notion_page_id: 3f5db6aa-17a8-813d-a1f3-e18d87ea1769
---
# 51. Users per country where count > 2

## Query
`sql
SELECT country, COUNT(*) AS user_count FROM users GROUP BY country HAVING COUNT(*) > 2;
`

## What This Does
Filters countries by user count.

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
