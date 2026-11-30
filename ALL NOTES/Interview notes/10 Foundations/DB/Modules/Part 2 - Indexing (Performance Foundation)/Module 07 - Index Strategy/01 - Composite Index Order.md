---
notion_page_id: 3f5db6aa-17a8-81a5-a084-faa5004d77df
---
# Composite Index Order

## Summary
The order of columns in a composite index matters. The leftmost prefix rule decides which queries can use the index.

## Example
```sql
CREATE INDEX idx_users_city_name ON users(city, full_name);
```

This index helps:
- WHERE city = 'Delhi'
- WHERE city = 'Delhi' AND full_name LIKE 'A%'

It does NOT help:
- WHERE full_name = 'Asha'

## Mermaid: Leftmost Prefix
```mermaid
flowchart LR
  A[(city, full_name)] --> B[Filter city only]
  A --> C[Filter city + full_name]
  A --> D[No help for full_name only]
```

## Mini-Lab
1. Create composite index on (city, full_name).
2. Run EXPLAIN with filters on city and on full_name.
3. Compare plans.

## Interview Questions
- What is the leftmost prefix rule?
- How do you choose column order in composite indexes?
