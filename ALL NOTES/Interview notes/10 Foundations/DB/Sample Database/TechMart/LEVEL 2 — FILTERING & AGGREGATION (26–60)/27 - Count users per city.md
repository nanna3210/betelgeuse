---
notion_page_id: 3f5db6aa-17a8-81c0-898b-e03a4867135f
---
# 27. Count users per city

## Query
`sql
SELECT city, COUNT(*) AS user_count FROM users GROUP BY city;
`

## What This Does
Counts users in each city.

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
