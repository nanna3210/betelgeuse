---
notion_page_id: 3f5db6aa-17a8-81b0-bbe6-e604da4c46c9
---
# 13. Sort products by price ascending

## Query
`sql
SELECT * FROM products ORDER BY price ASC;
`

## What This Does
Sorts products by cheapest first.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=13; Title=Sort products by price ascending; SQL=SELECT * FROM products ORDER BY price ASC;; Explain=Sorts products by cheapest first.; Tables=products}.Tables).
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
