---
notion_page_id: 3f5db6aa-17a8-81ca-911a-e87a62ee86de
---
# 19. Get employees whose name starts with A

## Query
`sql
SELECT * FROM employees WHERE emp_name LIKE 'A%';
`

## What This Does
Filters employees with names starting with A.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from $(@{N=19; Title=Get employees whose name starts with A; SQL=SELECT * FROM employees WHERE emp_name LIKE 'A%';; Explain=Filters employees with names starting with A.; Tables=employees}.Tables).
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
