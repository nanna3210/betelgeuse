---
notion_page_id: 3f5db6aa-17a8-81ab-8786-eb62ac90eba5
---
# 09. Get employees in IT department

## Query
`sql
SELECT * FROM employees WHERE department = 'IT';
`

## What This Does
Filters employees by department.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from $(@{N=9; Title=Get employees in IT department; SQL=SELECT * FROM employees WHERE department = 'IT';; Explain=Filters employees by department.; Tables=employees}.Tables).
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
