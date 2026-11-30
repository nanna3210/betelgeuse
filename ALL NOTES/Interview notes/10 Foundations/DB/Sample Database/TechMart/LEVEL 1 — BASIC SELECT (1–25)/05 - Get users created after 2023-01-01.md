---
notion_page_id: 3f5db6aa-17a8-81b0-b35c-d0fc9d328400
---
# 05. Get users created after 2023-01-01

## Query
`sql
SELECT * FROM users WHERE created_at > '2023-01-01';
`

## What This Does
Returns users created after the given date.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=5; Title=Get users created after 2023-01-01; SQL=SELECT * FROM users WHERE created_at > '2023-01-01';; Explain=Returns users created after the given date.; Tables=users}.Tables).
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
