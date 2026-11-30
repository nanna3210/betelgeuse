---
notion_page_id: 3f5db6aa-17a8-81c2-9cee-ed91bf84e2fd
---
```java
String text = "apple banana apple cherry banana apple cherry cherry banana";
List<String> top3 = Arrays.stream(text.split(" "))
    .collect(Collectors.groupingBy(w -> w, Collectors.counting()))
    .entrySet().stream()
    .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
    .limit(3)
    .map(Map.Entry::getKey)
    .collect(Collectors.toList());
// Expected: [apple, cherry, banana]
```

Let's break the **entire pipeline quickly**, then focus deeply on the part you asked about:

```java
.sorted(Map.Entry.<String, Long>comparingByValue().reversed())
```

---

# 1️⃣ First Step — Split Words

```java
Arrays.stream(text.split(" "))
```

Input text:

```text
apple banana apple cherry banana apple cherry cherry banana
```

After `split`:

```text
[apple, banana, apple, cherry, banana, apple, cherry, cherry, banana]
```

Type:

```java
Stream<String>
```

---

# 2️⃣ Word Frequency Map

```java
.collect(Collectors.groupingBy(w -> w, Collectors.counting()))
```

This creates a **frequency map**.

Result:

```java
Map<String, Long>
```

Map content:

|word|count|
|---|---|
|apple|3|
|banana|3|
|cherry|3|

Map:

```text
{apple=3, banana=3, cherry=3}
```

---

# 3️⃣ Convert Map → Entry Stream

```java
.entrySet().stream()
```

Map entry stream:

```text
[apple=3, banana=3, cherry=3]
```

Type:

```java
Stream<Map.Entry<String, Long>>
```

Each element looks like:

```text
Map.Entry<String,Long>
```

Example entry:

```text
("apple",3)
```

---

# 4️⃣ Sorting Step (Important Part)

```java
.sorted(Map.Entry.<String, Long>comparingByValue().reversed())
```

Let’s break it piece by piece.

---

# 5️⃣ `Map.Entry.comparingByValue()`

This is a **built-in comparator** that compares **map entries by value**.

Example entries:

```text
apple=3
banana=3
cherry=3
```

Comparator logic:

```java
(entry1, entry2) -> entry1.getValue().compareTo(entry2.getValue())
```

Meaning:

```text
sort by frequency
```

So normally it would produce:

```text
lowest → highest
```

Example:

```text
banana=1
apple=2
cherry=3
```

---

# 6️⃣ Why `<String, Long>` is Written

```java
Map.Entry.<String, Long>comparingByValue()
```

This is **explicit generic type declaration**.

It helps the compiler understand:

```java
Key type = String
Value type = Long
```

Without it Java can sometimes **fail type inference**.

So this:

```java
Map.Entry.<String, Long>comparingByValue()
```

means

```text
Comparator<Map.Entry<String,Long>>
```

---

# 7️⃣ `.reversed()`

Now we reverse the comparator.

Normal order:

```text
1  →  2  →  3
```

Reversed order:

```text
3  →  2  →  1
```

Meaning:

```text
highest frequency first
```

Comparator becomes:

```java
(entry1, entry2) -> entry2.getValue().compareTo(entry1.getValue())
```

---

# 8️⃣ Sorting Example

Before sorting:

```text
apple=3
banana=2
cherry=5
```

After:

```text
cherry=5
apple=3
banana=2
```

---

# 9️⃣ Full Sorting Flow

```mermaid
flowchart LR

A[Map Entry Stream]
A --> B[apple=3]
A --> C[banana=3]
A --> D[cherry=3]

B --> E[compare by value]
C --> E
D --> E

E --> F[reverse order]

F --> G[sorted entries]
```

---

# 🔟 Next Step — Limit Top 3

```java
.limit(3)
```

Keeps first 3 elements.

Example sorted list:

```text
cherry=5
apple=3
banana=2
orange=1
```

After limit:

```text
cherry=5
apple=3
banana=2
```

---

# 1️⃣1️⃣ Extract Only Words

```java
.map(Map.Entry::getKey)
```

Converts:

```text
cherry=5
apple=3
banana=2
```

Into:

```text
[cherry, apple, banana]
```

---

# 1️⃣2️⃣ Final Collection

```java
.collect(Collectors.toList())
```

Final result:

```java
List<String>
```

Example:

```text
[apple, cherry, banana]
```

---

# 1️⃣3️⃣ Visual Pipeline

```mermaid
flowchart LR

A[text string]

A --> B[split words]
B --> C[word stream]

C --> D[groupingBy counting]
D --> E[word frequency map]

E --> F[entrySet stream]

F --> G[sort by value]
G --> H[reverse order]

H --> I[top 3]

I --> J[get key]

J --> K[list result]
```

---

# 1️⃣4️⃣ Why This Pattern is Very Important

This pattern solves **many interview problems**:

|Problem|Solution Pattern|
|---|---|
|Top K frequent words|groupingBy + counting + sorting|
|Top K numbers|same pattern|
|Most frequent character|same|
|Log analytics|same|

Core pattern:

```java
groupingBy(...)
counting()
entrySet()
sorted()
limit()
```

---

# 1️⃣5️⃣ Cleaner Interview Version

```java
List<String> top3 =
Arrays.stream(text.split(" "))
      .collect(Collectors.groupingBy(
              Function.identity(),
              Collectors.counting()))
      .entrySet().stream()
      .sorted(Map.Entry.comparingByValue(Comparator.reverseOrder()))
      .limit(3)
      .map(Map.Entry::getKey)
      .toList();
```

---

✅ If you want, I can also show you **3 extremely powerful sorting tricks with Streams** (like **sorting by value then key**, **stable sorting**, **tie-breaking**) that interviewers love to ask.