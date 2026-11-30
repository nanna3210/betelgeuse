---
notion_page_id: 3f5db6aa-17a8-8195-a7d4-e92fb7ff3ffb
---
# 34. Count products per category

## Query
`sql
SELECT category, COUNT(*) AS product_count FROM products GROUP BY category;
`

## What This Does
Counts products in each category.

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
