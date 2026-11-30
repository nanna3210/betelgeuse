---
notion_page_id: 3f5db6aa-17a8-816b-be10-e4f80b12497a
---
# 01. Select all users

## Query
`sql
SELECT * FROM users;
`

## What This Does
Returns every row and column from the users table.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=1; Title=Select all users; SQL=SELECT * FROM users;; Explain=Returns every row and column from the users table.; Tables=users}.Tables).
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
