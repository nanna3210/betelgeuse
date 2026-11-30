---
notion_page_id: 3f5db6aa-17a8-8100-b330-c8658836377f
---
# Data Types

## Summary
Data types define what values a column can store and influence correctness, storage size, and performance.

## Common Types
- INT, BIGINT
- VARCHAR, TEXT
- DATE, DATETIME
- BOOLEAN
- DECIMAL

## Mermaid: Type Impacts
```mermaid
flowchart TD
  A[Data Type] --> B[Storage Size]
  A --> C[Indexing]
  A --> D[Sorting]
  A --> E[Validation]
```

## Beginner Example
```sql
CREATE TABLE payments (
  payment_id INT,
  amount DECIMAL(10,2),
  paid_at DATETIME
);
```

Why DECIMAL?
- Money must be exact.
- FLOAT causes rounding errors.

## Dry Run Example
```sql
INSERT INTO payments VALUES (1, 99.99, '2025-12-01 10:00:00');
```
The database checks each column against its data type before storing.

## Mini-Lab
1. Create columns: `price_float` FLOAT and `price_decimal` DECIMAL(10,2).
2. Insert 0.1 + 0.2 into both.
3. Compare results.

## Interview Questions
1. Why DECIMAL for money?
2. How does VARCHAR size affect storage?
3. Why is DATETIME better than storing dates as strings?
