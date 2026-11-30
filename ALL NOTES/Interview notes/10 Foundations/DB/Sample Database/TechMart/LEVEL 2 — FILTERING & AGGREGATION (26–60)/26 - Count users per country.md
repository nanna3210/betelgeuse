---
notion_page_id: 3f5db6aa-17a8-810f-8b90-d6b83728df19
---
# 26. Count users per country

## Query
`sql
SELECT country, COUNT(*) AS user_count FROM users GROUP BY country;
`

## What This Does
Counts users in each country.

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
