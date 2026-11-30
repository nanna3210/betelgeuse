---
notion_page_id: 3f5db6aa-17a8-81e2-9842-e5cf2846167b
---
# 17. Get users where country IN ('India'

## Query
`sql
'USA')
`

## What This Does
SELECT * FROM users WHERE country IN ('India','USA');

## Tables Used
- Filters users by a list of countries.

## Step-by-Step (Logical)
1. Read rows from $(@{N=17; Title=Get users where country IN ('India'; SQL='USA'); Explain=SELECT * FROM users WHERE country IN ('India','USA');; Tables=Filters users by a list of countries.}.Tables).
2. Apply filters/sorts if present.
3. Return the selected columns or aggregate.

## Mermaid Flow
`mermaid
flowchart LR
  A[Filters users by a list of countries.] --> B[Filter/Sort/Project]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
