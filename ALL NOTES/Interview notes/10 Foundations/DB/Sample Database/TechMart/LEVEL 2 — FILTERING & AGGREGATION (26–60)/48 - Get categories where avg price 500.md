---
notion_page_id: 3f5db6aa-17a8-81ac-af6a-cf30fd2ce0c7
---
# 48. Get categories where avg price > 500

## Query
`sql
SELECT category, AVG(price) AS avg_price FROM products GROUP BY category HAVING AVG(price) > 500;
`

## What This Does
Filters categories by average price.

## Tables Used
- products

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
