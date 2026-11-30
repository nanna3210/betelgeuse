---
notion_page_id: 3f5db6aa-17a8-8162-9e8c-c9538e79754d
---
# 23. Count active users

## Query
`sql
SELECT COUNT(*) AS active_users FROM users WHERE is_active = TRUE;
`

## What This Does
Counts users marked active.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=23; Title=Count active users; SQL=SELECT COUNT(*) AS active_users FROM users WHERE is_active = TRUE;; Explain=Counts users marked active.; Tables=users}.Tables).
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
