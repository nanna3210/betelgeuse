---
notion_page_id: 3f5db6aa-17a8-81f3-ae51-c4e31c6efd07
---
# 29. Total revenue from orders

## Query
`sql
SELECT SUM(total_amount) AS total_revenue FROM orders;
`

## What This Does
Sums all order totals.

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
