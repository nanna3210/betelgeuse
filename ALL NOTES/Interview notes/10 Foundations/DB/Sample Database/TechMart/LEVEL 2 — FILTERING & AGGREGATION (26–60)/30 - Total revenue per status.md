---
notion_page_id: 3f5db6aa-17a8-819c-a5e4-c9cf9096640e
---
# 30. Total revenue per status

## Query
`sql
SELECT status, SUM(total_amount) AS revenue FROM orders GROUP BY status;
`

## What This Does
Sums revenue by order status.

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
