---
notion_page_id: 3f5db6aa-17a8-814c-9b80-eb166419c30d
---
# 196. Detect product cannibalization (same category)

## Query
`sql
SELECT p1.product_id AS product_a, p2.product_id AS product_b, p1.category FROM products p1 JOIN products p2 ON p1.category = p2.category AND p1.product_id < p2.product_id;
`

## What This Does
Pairs of products in same category.

## Tables Used
- products

## Step-by-Step (Logical)
1. Prepare intermediate aggregates/joins.
2. Apply analytic/window logic if present.
3. Filter and return final results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Tables] --> B[Join/Aggregate]
  B --> C[Window/Filter]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
