---
notion_page_id: 3f5db6aa-17a8-81c0-97a9-f7fb28a0e446
---
# 53. Average order amount per status > 200

## Query
`sql
SELECT status, AVG(total_amount) AS avg_amount FROM orders GROUP BY status HAVING AVG(total_amount) > 200;
`

## What This Does
Filters statuses by avg order value.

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
