---
notion_page_id: 3f5db6aa-17a8-81ca-99e6-c7c29d421146
---
Yesss this is the moment it _clicks_ 💡  
Let’s walk through **exactly how HashSet stores objects in buckets** using your `Book` class.

---

## 🧱 Step 0 — Your Book Rules

You defined:

```java
@Override
public boolean equals(Object o) {
    Book book = (Book) o;
    return Objects.equals(id, book.id);
}

@Override
public int hashCode() {
    return Objects.hash(id);
}
```

So:  
👉 Books are the same if **id is same**

---

## 🧪 Step 1 — Create Books

```java
Book b1 = new Book(5L, "Spring", "111", "PubA");
Book b2 = new Book(5L, "Angular", "222", "PubB");
Book b3 = new Book(8L, "Java", "333", "PubC");

Set<Book> books = new HashSet<>();
```

---

## 🪣 Step 2 — HashSet Internal Buckets (Imagine 10 lockers)

```
Bucket 0
Bucket 1
Bucket 2
Bucket 3
Bucket 4
Bucket 5
Bucket 6
Bucket 7
Bucket 8
Bucket 9
```

HashSet doesn’t store items in a line — it stores them in **buckets based on hashCode**.

---

## ➕ Step 3 — Add b1 (id = 5)

### 1️⃣ Java calls:

```java
b1.hashCode() → Objects.hash(5) → 5
```

### 2️⃣ HashSet picks bucket:

```
bucketIndex = hashCode % numberOfBuckets
            = 5 % 10
            = 5
```

📦 Bucket 5 is empty → store b1 there.

```
Bucket 5 → [Book(id=5, title="Spring")]
```

---

## ➕ Step 4 — Add b2 (id = 5)

### 1️⃣ Java calls:

```java
b2.hashCode() → 5
```

Same bucket:

```
5 % 10 = 5
```

### 2️⃣ Bucket 5 already has b1

Now Java checks:

```java
b2.equals(b1) ?
```

equals compares ids:

```
5 == 5 → true
```

💥 HashSet says:

> Duplicate! Don’t add.

So bucket 5 still has only **b1**

---

## ➕ Step 5 — Add b3 (id = 8)

### 1️⃣ Java calls:

```java
b3.hashCode() → 8
```

### 2️⃣ Bucket:

```
8 % 10 = 8
```

Bucket 8 is empty → store b3

```
Bucket 8 → [Book(id=8, title="Java")]
```

---

## 🧾 Final Bucket State

```
Bucket 5 → [Book(id=5, title="Spring")]
Bucket 8 → [Book(id=8, title="Java")]
```

Even though we added **3 books**, only **2 are stored**.

---

## 🧠 The Flow in One Line

```
add(book)
   ↓
hashCode() → bucket number
   ↓
if bucket empty → store
if bucket not empty → use equals() to check duplicate
```

---

## ❌ What If hashCode Was Wrong?

If `b1.hashCode() = 5`  
and `b2.hashCode() = 99`

Then:

```
5 % 10 = bucket 5
99 % 10 = bucket 9
```

Different buckets → equals() never called → duplicate stored 😱

That’s why **hashCode must match equals logic**.

---

## 🎯 Final Mental Model

|Step|Method Used|Purpose|
|---|---|---|
|1|`hashCode()`|Choose bucket|
|2|`equals()`|Check duplicate inside bucket|

---

You’ve now learned what most devs use for years without truly understanding 👏

Want me to show a **small runnable Java program** that prints when hashCode and equals are called?

Love this request — Mermaid is PERFECT for this 🧠✨  
Here’s a visual flow of how **HashSet uses `hashCode()` and `equals()`**.

---

### 🪣 HashSet Bucket Storage Flow

```mermaid
flowchart TD

A["Add Book to HashSet"] --> B["Call hashCode()"]
B --> C["Calculate Bucket Index (hash % bucketCount)"]
C --> D{"Is Bucket Empty?"}

D -- Yes --> E["Store Book in Bucket"]
D -- No --> F["Compare with Existing Books using equals()"]

F --> G{"equals() returns true?"}
G -- Yes --> H["Duplicate Found - Do NOT Add"]
G -- No --> I["No Match - Add to Bucket List"]

E --> J["Done"]
H --> J
I --> J

```

---

### 🧠 How This Matches Your Code

|Step|What Happens|Your Method|
|---|---|---|
|1|HashSet asks for hash|`hashCode()`|
|2|Chooses bucket number|Based on `id`|
|3|If bucket has books|Compare using `equals()`|
|4|If equal found|Reject duplicate|
|5|If no equal|Store in same bucket|

---

### 📦 Example with Your Books

|Book|id|hashCode|Bucket|
|---|---|---|---|
|Spring|5|5|Bucket 5|
|Angular|5|5|Bucket 5 → equals() → duplicate ❌|
|Java|8|8|Bucket 8 ✅|

---

### 🔑 Golden Rule

> **hashCode decides WHERE**  
> **equals decides WHETHER**

Both must use the **same identity field (`id`)**.

---

If you want, I can also draw how a **HashMap** uses the same mechanism but stores **key–value pairs**.

in this we will see the case for Book b1 = new Book(5L, "Spring", "111", "PubA"); Book b2 = new Book(5L, "Angular", "222", "PubB"); Book b3 = new Book(8L, "Java", "333", "PubC"); Book b4 = new Book(6L, "Spring", "111", "PubA"); the b1 and b4 are same sntent although the id being different and how it is stored in different bucket explain with mermaid diagram

OHH this is a 🔥 question — now you're thinking like a real engineer.

You noticed:

|Book|id|title|isbn|publisher|
|---|---|---|---|---|
|b1|5|Spring|111|PubA|
|b4|6|Spring|111|PubA|

Content looks same… but **IDs are different**.

And your equality rule is:

```java
equals → compare ONLY id
hashCode → based ONLY on id
```

So Java does **NOT care** about title/isbn/publisher at all.

---

## 🧠 Why b1 and b4 go to DIFFERENT buckets

Because HashSet only uses what YOU told it defines identity — the `id`.

### Hash codes:

```
b1.hashCode() → hash(5) → 5
b4.hashCode() → hash(6) → 6
```

Different hash → different bucket → equals() is NEVER even checked.

Even if all other data matches.

---

## 📊 Mermaid Diagram — Bucket Storage Example

```mermaid
flowchart TD

subgraph Input Books
B1["b1: id=5, Spring"]
B2["b2: id=5, Angular"]
B3["b3: id=8, Java"]
B4["b4: id=6, Spring"]
end

B1 --> H1["hashCode=5"]
B2 --> H2["hashCode=5"]
B3 --> H3["hashCode=8"]
B4 --> H4["hashCode=6"]

H1 --> BK5["Bucket 5"]
H2 --> BK5
H3 --> BK8["Bucket 8"]
H4 --> BK6["Bucket 6"]

BK5 --> C1{"equals check?"}
C1 -->|b1 vs b2 → ids equal| D1["Duplicate → b2 NOT added"]

BK6 --> D2["b4 stored (no id match)"]
BK8 --> D3["b3 stored"]

BK5 --> D4["b1 stored"]
```

---

## 🔍 What Happens Step-by-Step

### ➕ Add b1 (id=5)

Bucket 5 empty → stored

### ➕ Add b2 (id=5)

Same bucket → equals(b1, b2) → IDs equal → rejected

### ➕ Add b3 (id=8)

Bucket 8 empty → stored

### ➕ Add b4 (id=6)

Bucket 6 empty → stored  
🚨 equals never runs against b1 because they are in different buckets

---

## 🎯 Final Stored Books in Set

|Bucket|Book|
|---|---|
|5|b1|
|6|b4|
|8|b3|

Even though **b1 and b4 look same**, Java sees:

```
id 5 ≠ id 6 → different books
```

Because **YOU defined identity = id only**.

---

## 🧠 Big Takeaway

> HashSet does NOT care about “similar looking data”  
> It ONLY cares about fields used in `equals()` and `hashCode()`

Right now:

```
Identity of Book = id
```

If you wanted content-based equality, you'd compare isbn instead.

---

Want to see what happens if equality was based on **isbn instead of id**?