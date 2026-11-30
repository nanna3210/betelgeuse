---
notion_page_id: 3f5db6aa-17a8-8138-912d-ebf20b2f628f
---
# 47. Count orders in 2024

## Query
`sql
SELECT COUNT(*) AS orders_2024 FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
`

## What This Does
Counts orders placed in 2024.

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
