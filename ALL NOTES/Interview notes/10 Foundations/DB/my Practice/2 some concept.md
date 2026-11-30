---
notion_page_id: 3f5db6aa-17a8-8127-b007-f5ef1aa4ed01
---
Got it—no fluff, just **clear thinking + Mermaid visuals**.

Let’s go through some **classic SQL patterns** so you can _see how SQL thinks_.

---

# 1️⃣ GROUP BY + COUNT (most fundamental)

### Query

```sql
SELECT province, COUNT(*)
FROM patients
GROUP BY province;
```

### Data

```text
ON, ON, BC, BC, BC
```

### Diagram

```mermaid
flowchart TD
A[All Rows] --> B{Group by province}

B --> C[ON]
B --> D[BC]

C --> C1[row]
C --> C2[row]

D --> D1[row]
D --> D2[row]
D --> D3[row]

C --> E1[count = 2]
D --> E2[count = 3]

E1 --> F[Result]
E2 --> F
```

### Output

```text
ON → 2
BC → 3
```

---

# 2️⃣ GROUP BY + SUM

### Query

```sql
SELECT customer_id, SUM(amount)
FROM orders
GROUP BY customer_id;
```

### Data

```text
101 → [100, 200]
102 → [50]
```

### Diagram

```mermaid
flowchart TD
A[Orders] --> B{Group by customer}

B --> C[101]
B --> D[102]

C --> C1[100]
C --> C2[200]

D --> D1[50]

C --> E1[SUM = 300]
D --> E2[SUM = 50]

E1 --> F[Result]
E2 --> F
```

---

# 3️⃣ GROUP BY + HAVING (filter groups)

### Query

```sql
SELECT customer_id, COUNT(*)
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;
```

### Diagram

```mermaid
flowchart TD
A[Orders] --> B{Group by customer}

B --> C[101 → 2 rows]
B --> D[102 → 1 row]

C --> E1[Pass (2 > 1)]
D --> E2[Reject]

E1 --> F[Result]
```

---

# 4️⃣ JOIN (combine tables)

### Query

```sql
SELECT p.name, o.amount
FROM customers p
JOIN orders o ON p.id = o.customer_id;
```

### Diagram

```mermaid
flowchart TD
A[Customers] --> C[JOIN]
B[Orders] --> C

C --> D[Matched rows]

D --> E[Combined output]
```

### Thinking

```text
Take one row from customers
Match with orders
Merge them
```

---

# 5️⃣ GROUP BY + JOIN (very common)

### Query

```sql
SELECT d.name, COUNT(*)
FROM doctors d
JOIN admissions a 
ON d.id = a.doctor_id
GROUP BY d.name;
```

### Diagram

```mermaid
flowchart TD
A[Doctors] --> C[JOIN]
B[Admissions] --> C

C --> D[Combined rows]

D --> E{Group by doctor}

E --> F[Doctor A → rows]
E --> G[Doctor B → rows]

F --> H[count]
G --> I[count]

H --> J[Result]
I --> J
```

---

# 6️⃣ ORDER BY (final step)

### Query

```sql
ORDER BY count DESC
```

### Diagram

```mermaid
flowchart TD
A[Grouped Result] --> B[Sort by count desc] --> C[Final Output]
```

---

# 🧠 Final Mental Model (this is what you should remember)

```mermaid
flowchart TD
A[Raw Table] --> B[JOIN (optional)]
B --> C[WHERE (filter rows)]
C --> D[GROUP BY (make groups)]
D --> E[AGGREGATE (COUNT, SUM...)]
E --> F[HAVING (filter groups)]
F --> G[ORDER BY]
G --> H[Final Result]
```

---

If you understand this flow, you can solve almost any SQL question.

If you want, next I’ll take a **real interview-level query** and break it in this same diagram style.