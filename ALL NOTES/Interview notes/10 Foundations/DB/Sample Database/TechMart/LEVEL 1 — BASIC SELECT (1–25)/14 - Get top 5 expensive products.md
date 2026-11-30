---
notion_page_id: 3f5db6aa-17a8-81aa-bab1-da97fcdd3a93
---
# 14. Get top 5 expensive products

## Query
`sql
SELECT * FROM products ORDER BY price DESC LIMIT 5;
`

## What This Does
Returns top 5 most expensive products.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=14; Title=Get top 5 expensive products; SQL=SELECT * FROM products ORDER BY price DESC LIMIT 5;; Explain=Returns top 5 most expensive products.; Tables=products}.Tables).
2. Apply filters/sorts if present.
3. Return the selected columns or aggregate.

## Mermaid Flow
`mermaid
flowchart LR
  A[products] --> B[Filter/Sort/Project]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
