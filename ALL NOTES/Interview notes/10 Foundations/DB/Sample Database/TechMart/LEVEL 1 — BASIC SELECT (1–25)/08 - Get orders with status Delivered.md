---
notion_page_id: 3f5db6aa-17a8-8162-9215-d34ab995784f
---
# 08. Get orders with status = Delivered

## Query
`sql
SELECT * FROM orders WHERE status = 'Delivered';
`

## What This Does
Filters orders by status.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read rows from $(@{N=8; Title=Get orders with status = Delivered; SQL=SELECT * FROM orders WHERE status = 'Delivered';; Explain=Filters orders by status.; Tables=orders}.Tables).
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
