---
notion_page_id: 3f5db6aa-17a8-8188-bf0e-e6f1747adca9
---
# 41. Count inactive users

## Query
`sql
SELECT COUNT(*) AS inactive_users FROM users WHERE is_active = FALSE;
`

## What This Does
Counts users not active.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Apply filters (WHERE) if present.
3. Group rows if GROUP BY exists.
4. Apply HAVING to filter groups.
5. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Filter]
  B --> C[Group/Aggregate]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
