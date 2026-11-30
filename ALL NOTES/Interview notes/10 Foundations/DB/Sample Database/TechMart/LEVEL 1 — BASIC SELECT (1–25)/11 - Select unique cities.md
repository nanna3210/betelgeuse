---
notion_page_id: 3f5db6aa-17a8-81db-93eb-ea8b395c9012
---
# 11. Select unique cities

## Query
`sql
SELECT DISTINCT city FROM users;
`

## What This Does
Returns distinct city values from users.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=11; Title=Select unique cities; SQL=SELECT DISTINCT city FROM users;; Explain=Returns distinct city values from users.; Tables=users}.Tables).
2. Apply filters/sorts if present.
3. Return the selected columns or aggregate.

## Mermaid Flow
`mermaid
flowchart LR
  A[users] --> B[Filter/Sort/Project]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
