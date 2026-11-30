---
notion_page_id: 3f5db6aa-17a8-8193-906b-fbae1ff3b2cd
---
# 25. Get maximum employee salary

## Query
`sql
SELECT MAX(salary) AS max_salary FROM employees;
`

## What This Does
Finds highest salary.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from $(@{N=25; Title=Get maximum employee salary; SQL=SELECT MAX(salary) AS max_salary FROM employees;; Explain=Finds highest salary.; Tables=employees}.Tables).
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
