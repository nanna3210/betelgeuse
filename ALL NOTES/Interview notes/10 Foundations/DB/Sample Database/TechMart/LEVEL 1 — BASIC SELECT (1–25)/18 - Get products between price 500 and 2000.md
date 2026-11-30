---
notion_page_id: 3f5db6aa-17a8-819f-8a77-e5fecff090e9
---
# 18. Get products between price 500 and 2000

## Query
`sql
SELECT * FROM products WHERE price BETWEEN 500 AND 2000;
`

## What This Does
Filters products by a price range.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=18; Title=Get products between price 500 and 2000; SQL=SELECT * FROM products WHERE price BETWEEN 500 AND 2000;; Explain=Filters products by a price range.; Tables=products}.Tables).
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
