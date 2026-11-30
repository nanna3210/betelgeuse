---
notion_page_id: 3f5db6aa-17a8-81d5-adb2-fa05be2f291b
---
# 16. Get users where city = Delhi

## Query
`sql
SELECT * FROM users WHERE city = 'Delhi';
`

## What This Does
Filters users by city Delhi.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=16; Title=Get users where city = Delhi; SQL=SELECT * FROM users WHERE city = 'Delhi';; Explain=Filters users by city Delhi.; Tables=users}.Tables).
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
