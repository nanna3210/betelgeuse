---
notion_page_id: 3f5db6aa-17a8-8190-a092-c06cf89513e0
---
# 22. Count total users

## Query
`sql
SELECT COUNT(*) AS total_users FROM users;
`

## What This Does
Counts all users.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=22; Title=Count total users; SQL=SELECT COUNT(*) AS total_users FROM users;; Explain=Counts all users.; Tables=users}.Tables).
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
