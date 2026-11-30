---
notion_page_id: 3f5db6aa-17a8-816c-abfa-c77ba29a260b
---
# 03. Get all active users

## Query
`sql
SELECT * FROM users WHERE is_active = TRUE;
`

## What This Does
Filters users to only those marked active.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=3; Title=Get all active users; SQL=SELECT * FROM users WHERE is_active = TRUE;; Explain=Filters users to only those marked active.; Tables=users}.Tables).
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
