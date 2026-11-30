---
notion_page_id: 3f5db6aa-17a8-81cf-9fd5-e4fd2848fbf8
---
# 04. Get users from India

## Query
`sql
SELECT * FROM users WHERE country = 'India';
`

## What This Does
Filters users by country.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from $(@{N=4; Title=Get users from India; SQL=SELECT * FROM users WHERE country = 'India';; Explain=Filters users by country.; Tables=users}.Tables).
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
