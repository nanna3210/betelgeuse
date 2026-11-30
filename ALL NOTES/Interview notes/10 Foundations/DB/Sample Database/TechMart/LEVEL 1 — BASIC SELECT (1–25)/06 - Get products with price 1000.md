---
notion_page_id: 3f5db6aa-17a8-8150-bc74-dd748a5b906f
---
# 06. Get products with price > 1000

## Query
`sql
SELECT * FROM products WHERE price > 1000;
`

## What This Does
Filters products priced above 1000.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=6; Title=Get products with price > 1000; SQL=SELECT * FROM products WHERE price > 1000;; Explain=Filters products priced above 1000.; Tables=products}.Tables).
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
