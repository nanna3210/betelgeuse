---
notion_page_id: 3f5db6aa-17a8-814c-b732-ea57b9253062
---
# 07. Get products with stock < 10

## Query
`sql
SELECT * FROM products WHERE stock < 10;
`

## What This Does
Shows products with low stock.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=7; Title=Get products with stock < 10; SQL=SELECT * FROM products WHERE stock < 10;; Explain=Shows products with low stock.; Tables=products}.Tables).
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
