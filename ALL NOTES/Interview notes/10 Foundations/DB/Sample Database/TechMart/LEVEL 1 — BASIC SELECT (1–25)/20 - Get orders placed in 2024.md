---
notion_page_id: 3f5db6aa-17a8-816d-8a42-fc1c1385b3f7
---
# 20. Get orders placed in 2024

## Query
`sql
SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';
`

## What This Does
Filters orders in year 2024.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read rows from $(@{N=20; Title=Get orders placed in 2024; SQL=SELECT * FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01';; Explain=Filters orders in year 2024.; Tables=orders}.Tables).
2. Apply filters/sorts if present.
3. Return the selected columns or aggregate.

## Mermaid Flow
`mermaid
flowchart LR
  A[orders] --> B[Filter/Sort/Project]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
