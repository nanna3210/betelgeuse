---
notion_page_id: 3f5db6aa-17a8-81a5-8df4-c50aa59cf22b
---
Love this question — this is **SQL toolbox knowledge** 🧰  
I’ll group them clearly into **STRING functions** and **NUMBER functions**, with what each one does.

> ⚠️ Some functions differ slightly between MySQL / PostgreSQL / SQL Server / Oracle, but these are the **most commonly available across databases**.

---

# 🔤 STRING FUNCTIONS IN SQL

Used to manipulate text (VARCHAR, TEXT, CHAR columns)

---

## ✂️ 1. Changing Case

|Function|What it does|Example|
|---|---|---|
|`UPPER(str)`|Converts to uppercase|`UPPER('nanna') → 'NANNA'`|
|`LOWER(str)`|Converts to lowercase|`LOWER('SQL') → 'sql'`|
|`INITCAP(str)`|Capitalizes each word (some DBs)|`INITCAP('hello world') → 'Hello World'`|

---

## 📏 2. Length & Size

|Function|What it does|
|---|---|
|`LENGTH(str)`|Number of characters|
|`CHAR_LENGTH(str)`|Character count (safer for multibyte)|
|`LEN(str)`|Length (SQL Server)|

```sql
SELECT LENGTH('Database'); -- 8
```

---

## ✂️ 3. Extracting Part of a String

|Function|What it does|
|---|---|
|`SUBSTRING(str, start, length)`|Extracts part of string|
|`SUBSTR(str, start, length)`|Same as above (Oracle/MySQL)|
|`LEFT(str, n)`|First n characters|
|`RIGHT(str, n)`|Last n characters|

```sql
SELECT SUBSTRING('NANNA', 1, 3); -- NAN
SELECT LEFT('NANNA', 2); -- NA
```

---

## 🔍 4. Searching in Strings

|Function|What it does|
|---|---|
|`POSITION(sub IN str)`|Finds position|
|`INSTR(str, sub)`|Position of substring|
|`CHARINDEX(sub, str)`|SQL Server version|

```sql
SELECT POSITION('a' IN 'nanna'); -- 2
```

---

## 🔁 5. Replacing Text

|Function|What it does|
|---|---|
|`REPLACE(str, old, new)`|Replaces text|
|`TRANSLATE(str, from, to)`|Character-by-character replace|

```sql
SELECT REPLACE('I like Java', 'Java', 'SQL');
```

---

## 🧹 6. Removing Spaces

|Function|What it does|
|---|---|
|`TRIM(str)`|Removes spaces both sides|
|`LTRIM(str)`|Left side only|
|`RTRIM(str)`|Right side only|

```sql
SELECT TRIM('  Nanna  ');
```

---

## 🧬 7. Concatenation (Joining Strings)

|Function|What it does|
|---|---|
|`CONCAT(str1, str2, ...)`|Joins strings|
|`str1||
|`CONCAT_WS(sep, str1, str2)`|Join with separator|

```sql
SELECT CONCAT('Hello', ' ', 'World');
SELECT 'Order ' || order_id;
```

---

## 🔄 8. Other Useful String Functions

|Function|What it does|
|---|---|
|`REVERSE(str)`|Reverses string|
|`ASCII(char)`|ASCII value|
|`CHR(num)` / `CHAR(num)`|Character from ASCII|
|`FORMAT(num, d)`|Formats number as string|
|`SPLIT_PART(str, delim, n)`|Get nth part (Postgres)|

---

# 🔢 NUMBER FUNCTIONS IN SQL

Used for numeric calculations

---

## ➕ 1. Basic Math

|Function|What it does|
|---|---|
|`ABS(n)`|Absolute value|
|`SIGN(n)`|-1, 0, or 1|
|`MOD(a, b)`|Remainder|
|`POWER(a, b)`|a raised to power b|
|`SQRT(n)`|Square root|

```sql
SELECT ABS(-10); -- 10
SELECT POWER(2,3); -- 8
```

---

## 🔢 2. Rounding Functions

|Function|What it does|
|---|---|
|`ROUND(n, d)`|Round to d decimals|
|`CEIL(n)` / `CEILING(n)`|Round up|
|`FLOOR(n)`|Round down|
|`TRUNC(n, d)`|Truncate decimals|

```sql
SELECT ROUND(12.3456, 2); -- 12.35
SELECT FLOOR(12.9); -- 12
```

---

## 🎲 3. Random & Constants

|Function|What it does|
|---|---|
|`RAND()` / `RANDOM()`|Random number|
|`PI()`|Value of π|

---

## 📊 4. Logarithmic & Exponential

|Function|What it does|
|---|---|
|`EXP(n)`|eⁿ|
|`LOG(n)`|Natural log|
|`LOG10(n)`|Base-10 log|

---

## 🔁 5. Trigonometric Functions

|Function|What it does|
|---|---|
|`SIN(n)`|Sine|
|`COS(n)`|Cosine|
|`TAN(n)`|Tangent|
|`ASIN(n)`|Arc sine|
|`ACOS(n)`|Arc cosine|
|`ATAN(n)`|Arc tangent|

(Used in scientific or geo calculations)

---

## 🧮 6. Number Formatting

|Function|What it does|
|---|---|
|`FORMAT(n, d)`|Format number with decimals|
|`CAST(n AS type)`|Convert type|
|`CONVERT(type, n)`|Convert type (SQL Server)|

---

# 🧠 BONUS: Aggregate Number Functions (Very Common)

|Function|What it does|
|---|---|
|`SUM(col)`|Total|
|`AVG(col)`|Average|
|`MIN(col)`|Minimum|
|`MAX(col)`|Maximum|
|`COUNT(col)`|Count|

---

If you want next, I can give you:  
✅ Date & Time functions  
✅ Interview query examples using these functions  
✅ DB-specific differences (MySQL vs Postgres vs SQL Server)