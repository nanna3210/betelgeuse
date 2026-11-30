---
notion_page_id: 3f5db6aa-17a8-810f-bd25-c78e4f987b38
---
# 164. Rank products by price

## Query
`sql
SELECT product_id, product_name, price, RANK() OVER (ORDER BY price DESC) AS rnk FROM products;
`

## What This Does
Ranks products by price.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read base rows.
2. Apply window partition and order.
3. Compute window function per row.
4. Return results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Rows] --> B[Partition/Order]
  B --> C[Window Function]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
