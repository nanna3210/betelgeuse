---
notion_page_id: 3f5db6aa-17a8-81ac-bc07-f93234260a98
---
# 02. Select full_name and email from users

## Query
`sql
SELECT full_name, email FROM users;
`

## What This Does
Returns only name and email columns for all users.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=2; Title=Select full_name and email from users; SQL=SELECT full_name, email FROM users;; Explain=Returns only name and email columns for all users.; Tables=users}.Tables).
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
