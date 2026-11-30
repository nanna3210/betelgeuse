---
notion_page_id: 3f5db6aa-17a8-813f-93a7-d90b44f9ccdc
---
# 39. Orders per year

## Query
`sql
SELECT YEAR(order_date) AS yr, COUNT(*) AS order_count FROM orders GROUP BY yr ORDER BY yr;
`

## What This Does
Counts orders per year.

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
