---
notion_page_id: 3f5db6aa-17a8-8103-bb26-d741d22d895a
---
# 15. Get first 10 users

## Query
`sql
SELECT * FROM users LIMIT 10;
`

## What This Does
Returns the first 10 users.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=15; Title=Get first 10 users; SQL=SELECT * FROM users LIMIT 10;; Explain=Returns the first 10 users.; Tables=users}.Tables).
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
