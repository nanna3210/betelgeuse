---
notion_page_id: 3f5db6aa-17a8-8108-bbbe-d69de991e33f
---
# NULL Behavior and How It Depends On…

## Summary
NULL means unknown. Its behavior changes depending on query writing, data modeling, joins, and normalization.

---

## 1. Query Writing
- `NULL = NULL` is not true.
- Use `IS NULL` and `IS NOT NULL`.

```sql
SELECT * FROM users WHERE city IS NULL;
```

Aggregates:
- `COUNT(*)` counts all rows.
- `COUNT(column)` ignores NULLs.

```sql
SELECT COUNT(*) FROM users;
SELECT COUNT(city) FROM users;
```

---

## 2. Data Modeling
Nullable columns make inserts easier but logic harder.
- Too many NULLs = weak model.
- Split optional attributes into separate tables.

---

## 3. Joins
LEFT JOIN introduces NULLs for missing matches.

```sql
SELECT u.user_id, o.order_id
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id;
```

```mermaid
flowchart LR
  A[Users] --> B[LEFT JOIN Orders]
  B --> C[Matched Rows]
  B --> D[NULL order_id for no match]
```

---

## 4. Normalization
Normalization reduces NULL-heavy tables by splitting optional data into related tables.

Example:
- `users` has core fields
- `user_profiles` has optional fields

---

## Mini-Lab
1. Create `users` with nullable `phone`.
2. Insert some rows with NULL.
3. Compare `COUNT(*)` vs `COUNT(phone)`.

## Interview Questions
1. Why does `NULL = NULL` return unknown?
2. Why do aggregates ignore NULL?
3. How do LEFT JOINs create NULLs?
