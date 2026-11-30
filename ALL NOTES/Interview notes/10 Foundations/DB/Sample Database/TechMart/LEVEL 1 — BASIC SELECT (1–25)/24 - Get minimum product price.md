---
notion_page_id: 3f5db6aa-17a8-817a-8c23-f961f8fa1602
---
# 24. Get minimum product price

## Query
`sql
SELECT MIN(price) AS min_price FROM products;
`

## What This Does
Finds lowest product price.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from $(@{N=24; Title=Get minimum product price; SQL=SELECT MIN(price) AS min_price FROM products;; Explain=Finds lowest product price.; Tables=products}.Tables).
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
