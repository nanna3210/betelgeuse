---
notion_page_id: 3f5db6aa-17a8-8166-b607-ee5f9c7c8b18
---
# FROM → WHERE → SELECT → ORDER BY

## Summary
The most common query pipeline. Understanding it explains why filtering should be early and sorting should be last.

## Example
```sql
SELECT full_name, city
FROM users
WHERE city = 'Bengaluru'
ORDER BY full_name;
```

## Logical Steps
1. FROM users
2. WHERE city = Bengaluru
3. SELECT full_name, city
4. ORDER BY full_name

## Physical Possibilities
- If there is an index on city, the engine can seek matching rows.
- If there is an index on full_name and city, sorting can be avoided.

## EXPLAIN Pattern
- Range scan or index scan on city
- Filesort if no ORDER BY index

## Mini-Lab
1. Create indexes:
```sql
CREATE INDEX idx_users_city ON users(city);
CREATE INDEX idx_users_city_name ON users(city, full_name);
```
2. Run EXPLAIN on the query.
3. Compare plan with and without composite index.

## Interview Questions
- Why does ORDER BY sometimes use filesort even with an index?
- How does index order match ORDER BY?

## Mermaid: Basic Pipeline
```mermaid
flowchart LR
  A[FROM] --> B[WHERE]
  B --> C[SELECT]
  C --> D[ORDER BY]
```


