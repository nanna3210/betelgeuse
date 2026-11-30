---
notion_page_id: 3f5db6aa-17a8-81be-a8f4-c8aa26320573
---
# 44. Find average order amount

## Query
`sql
SELECT AVG(total_amount) AS avg_order_amount FROM orders;
`

## What This Does
Computes average order value.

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
