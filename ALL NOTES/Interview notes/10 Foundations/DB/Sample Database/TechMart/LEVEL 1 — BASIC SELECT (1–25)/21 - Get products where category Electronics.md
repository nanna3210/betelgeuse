---
notion_page_id: 3f5db6aa-17a8-81fc-8cf2-f5c50d4cb09f
---
# 21. Get products where category = Electronics

## Query
`sql
SELECT * FROM products WHERE category = 'Electronics';
`

## What This Does
Filters products by category.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=21; Title=Get products where category = Electronics; SQL=SELECT * FROM products WHERE category = 'Electronics';; Explain=Filters products by category.; Tables=products}.Tables).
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
