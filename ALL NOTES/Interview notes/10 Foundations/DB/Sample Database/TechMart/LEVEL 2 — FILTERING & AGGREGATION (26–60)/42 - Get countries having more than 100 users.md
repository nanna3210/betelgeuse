---
notion_page_id: 3f5db6aa-17a8-814f-999e-e715c77ab979
---
# 42. Get countries having more than 100 users

## Query
`sql
SELECT country, COUNT(*) AS user_count FROM users GROUP BY country HAVING COUNT(*) > 100;
`

## What This Does
Filters countries with more than 100 users.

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
