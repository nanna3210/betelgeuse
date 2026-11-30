---
notion_page_id: 3f5db6aa-17a8-8105-b474-d05d170db663
---
# 12. Sort users by created_at descending

## Query
`sql
SELECT * FROM users ORDER BY created_at DESC;
`

## What This Does
Sorts users by newest first.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=12; Title=Sort users by created_at descending; SQL=SELECT * FROM users ORDER BY created_at DESC;; Explain=Sorts users by newest first.; Tables=users}.Tables).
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
