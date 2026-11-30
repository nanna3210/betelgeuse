---
notion_page_id: 3f5db6aa-17a8-8126-992a-fde1f9004e3b
---
# 10. Get employees with salary > 50000

## Query
`sql
SELECT * FROM employees WHERE salary > 50000;
`

## What This Does
Shows employees with salary above 50000.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from $(@{N=10; Title=Get employees with salary > 50000; SQL=SELECT * FROM employees WHERE salary > 50000;; Explain=Shows employees with salary above 50000.; Tables=employees}.Tables).
2. Apply filters/sorts if present.
3. Return the selected columns or aggregate.

## Mermaid Flow
`mermaid
flowchart LR
  A[employees] --> B[Filter/Sort/Project]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
