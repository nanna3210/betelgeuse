---
notion_page_id: 3f5db6aa-17a8-8121-8e86-dfc1f47f7ef4
---
# Table = File

## Summary
Most RDBMS store a table as one or more files on disk. Each file contains pages (blocks) of rows.
## Real Structure of a Table
```mermaid
flowchart TD
    A[Table] --> B[File on Disk]
    B --> C[Pages / Blocks]
    C --> D[Rows]
```

## Mental Model #1 — Warehouse
```mermaid
flowchart TD
    A[Warehouse] --> B[Boxes]
    B --> C[Items]
```
Warehouse = Table  
Boxes = Pages  
Items = Rows

If you want one item,  
you open the whole box.

Database works the same way.
## What Is a Page?
A page is the **smallest unit of disk read**.

Database does NOT read:

- 1 row
    
- 1 column
    

It reads:

- 1 page
    

Typical page size:

- 8KB (PostgreSQL)
    
- 16KB (MySQL InnoDB)
## What a Page Looks Like
```mermaid
flowchart TD
    A[Page] --> B[Header Metadata]
    A --> C[Row 1]
    A --> D[Row 2]
    A --> E[Row 3]
    A --> F[Free Space]
```
A page contains:

- Header (metadata)
    
- Row data
    
- Free space for future inserts

## What Happens When You Run SELECT?
Example:
```sql
SELECT name FROM users;
```

Even though you selected only one column… Database does this:
```mermaid
flowchart TD
    A[Query] --> B[Find Table File]
    B --> C[Read Page 1]
    C --> D[Extract Rows]
    D --> E[Read Page 2]
    E --> F[Extract Rows]
    F --> G[Return Result]
```

Important:

Database reads the whole page  ->  Then removes unwanted columns
Projection happens AFTER reading.
## Mental Model #2 — Library
You want one sentence from a book.
You still take the entire book from the shelf.
Database does the same with pages.
## Buffer Cache (Memory Layer)
Database does not read disk every time.
It uses memory called:
👉 Buffer Cache
Here is the flow:
```mermaid
flowchart LR
    A[Disk] --> B[Buffer Cache RAM]
    B --> C[Query Execution]
```
If page is already in memory:
- Very fast
If not:
- Disk read (slow)
## Mental Model #3 — Kitchen Pantry
```mermaid
flowchart LR
    A[Grocery Store] --> B[Pantry]
    B --> C[Cooking]
```
Grocery Store = Disk  
Pantry = Memory  
Cooking = Query

If ingredient in pantry → fast  
If not → go to store → slow

That’s why first query slow, second fast.
## Sequential vs Random I/O
Two types of disk reads:

### 🔹 Sequential Read

Reading pages in order.
```mermaid
flowchart LR
    A[Page 1] --> B[Page 2] --> C[Page 3] --> D[Page 4]
```
Fast.


### 🔹 Random Read

Jumping between pages.
```mermaid
flowchart TD
    A[Page 10]
    B[Page 200]
    C[Page 35]
    D[Page 900]
```
Slower.

Full table scan → mostly sequential  
Index lookup → often random

This becomes important in performance tuning.
## Page Size Calculation (Beginner Math)
Let’s calculate like a senior engineer.
Page size = 8KB  
8KB = 8192 bytes
Row size = 200 bytes

Rows per page:
8192 / 200 ≈ 40 rows per page
If table has 1,000,000 rows:
1,000,000 / 40 = 25,000 pages

Full table scan = 25,000 page reads

Now you understand I/O cost.

## LAB EXERCISES (Simple Beginner Friendly)
### Lab 1 — See Full Table Scan
```sql
CREATE TABLE test_storage (
  id INT PRIMARY KEY,
  name TEXT,
  age INT
);
```
Insert many rows.

Then:
```sql
EXPLAIN SELECT * FROM test_storage;
```

You should see:

Seq Scan
That means:  
Database scanning page by page.
### Lab 2 — Observe Cache Effect

Run:
```sql
SELECT COUNT(*) FROM test_storage;
```
Run it twice.

Second time faster.
Why?
Because pages are in buffer cache.
## INTERVIEW QUESTIONS (Beginner to Senior)
### Beginner

1. What is a page?
    
2. Why database reads page not row?
    
3. What is buffer cache?
    
4. Why first query slow, second fast?
    

### Intermediate

5. Sequential vs random I/O?
    
6. What is heap storage?
    
7. What is page header?
    
8. What happens during full table scan?
    

### Senior

9. How page size affects performance?
    
10. How fragmentation happens?
    
11. How page splits occur?
    
12. How buffer eviction works?

## Final Beginner Mental Model

Always remember:
```mermaid
flowchart TD
    A[Table] --> B[File]
    B --> C[Pages]
    C --> D[Rows]
```

and 
```mermaid
flowchart LR
    A[Disk] --> B[Memory Buffer] --> C[Query]
```
This is the foundation of database engineering


