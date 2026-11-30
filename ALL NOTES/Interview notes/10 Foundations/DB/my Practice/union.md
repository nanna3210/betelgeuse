---
notion_page_id: 3f5db6aa-17a8-81b5-af90-ed0d937feaee
---
Fair point—those images weren’t helping. Let’s keep it **clean, structured, and visual using tables + diagrams only**.

---

# 🧾 Problem

Combine **patients + doctors** into one result with a `role` column.

---

# 🗂️ Tables (Input)

## 🟦 `patients`

|patient_id|first_name|last_name|
|---|---|---|
|1|John|Doe|
|2|Alice|Smith|

---

## 🟩 `doctors`

|doctor_id|first_name|last_name|
|---|---|---|
|101|Raj|Kumar|
|102|Smith|Lee|

---

# ✅ SQL Query

```sql
SELECT first_name, last_name, 'Patient' AS role FROM patients
UNION ALL
SELECT first_name, last_name, 'Doctor' AS role FROM doctors;
```

---

# 📊 Result (Output)

|first_name|last_name|role|
|---|---|---|
|John|Doe|Patient|
|Alice|Smith|Patient|
|Raj|Kumar|Doctor|
|Smith|Lee|Doctor|

---

# ☕ Java Analogy

```java
record Person(String firstName, String lastName, String role) {}

List<Person> result =
    Stream.concat(
        patients.stream().map(p -> new Person(p.firstName, p.lastName, "Patient")),
        doctors.stream().map(d -> new Person(d.firstName, d.lastName, "Doctor"))
    ).toList();
```

---

# 🧠 Diagram (Simple & Clear)

```
patients                doctors
---------               ---------
John Doe                Raj Kumar
Alice Smith             Smith Lee
     |                        |
     |                        |
     -------- UNION ALL -------
                 |
                 v
      Combined Result Table
```

---

# 🔥 Important Rules

### 1. Same number of columns

✔ Must match  
❌ Otherwise → error

---

### 2. Same order matters

- SQL matches by **position**, not column name
    

---

### 3. Compatible data types

- String ↔ String ✔
    
- String ↔ Number ❌
    

---

### 4. UNION vs UNION ALL

|Type|Behavior|
|---|---|
|UNION|Removes duplicates|
|UNION ALL|Keeps all rows (faster ✅)|

---

# 🧠 Easy Memory Trick

- `UNION ALL` = **append lists**
    
- `UNION` = **append + distinct**
    

---

# 🎯 Interview Answer

> `UNION ALL` is like concatenating two lists in Java, while `UNION` is concatenation followed by removing duplicates using `distinct()`.

---

Next, I can explain **JOIN (INNER / LEFT / RIGHT)** in the _same format_—that’s the most important topic after this.