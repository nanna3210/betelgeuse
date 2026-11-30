---
notion_page_id: 3f5db6aa-17a8-81e1-8253-d0cde6301bf0
---
Let’s go **step-by-step through the stream pipeline** and see **what each stage returns**.

```java
String s = "Hello World";
String vowels = "aeiouAEIOU";

Map<String, Long> result = s.chars()
    .filter(Character::isLetter)
    .mapToObj(c -> vowels.indexOf(c) >= 0 ? "vowels" : "consonants")
    .collect(Collectors.groupingBy(t -> t, Collectors.counting()));
```

---

# 1️⃣ `s.chars()`

### What it returns

```java
IntStream
```

It converts the **String into a stream of character Unicode values (int)**.

Example characters:

```
H e l l o   W o r l d
```

Unicode values produced:

```
72 101 108 108 111 32 87 111 114 108 100
```

So the stream looks like:

```
IntStream → [72,101,108,108,111,32,87,111,114,108,100]
```

---

# 2️⃣ `.filter(Character::isLetter)`

### What it returns

Still an **IntStream**.

It removes **non-letter characters** (like spaces, punctuation).

Space `" "` has ASCII **32**, which is **not a letter**, so it is removed.

Before filter

```
[72,101,108,108,111,32,87,111,114,108,100]
```

After filter

```
[72,101,108,108,111,87,111,114,108,100]
```

Characters now:

```
H e l l o W o r l d
```

---

# 3️⃣ `.mapToObj(...)`

### What it returns

```
Stream<String>
```

Because `mapToObj` converts **primitive stream → object stream**.

Lambda:

```java
c -> vowels.indexOf(c) >= 0 ? "vowels" : "consonants"
```

Logic:

```
if character is inside vowels string → "vowels"
else → "consonants"
```

---

### Step-by-step mapping

|char|check|result|
|---|---|---|
|H|not vowel|consonants|
|e|vowel|vowels|
|l|consonant|consonants|
|l|consonant|consonants|
|o|vowel|vowels|
|W|consonant|consonants|
|o|vowel|vowels|
|r|consonant|consonants|
|l|consonant|consonants|
|d|consonant|consonants|

So the stream becomes:

```
Stream<String>

[
consonants,
vowels,
consonants,
consonants,
vowels,
consonants,
vowels,
consonants,
consonants,
consonants
]
```

---

# 4️⃣ `.collect(groupingBy(...))`

Now we collect the stream into a **Map**.

Collector used:

```java
Collectors.groupingBy(t -> t, Collectors.counting())
```

## Parameter 1 — classifier

```java
t -> t
```

Identity function.

Meaning:

```
group by the value itself
```

So keys become:

```
"vowels"
"consonants"
```

---

## Parameter 2 — downstream collector

```
Collectors.counting()
```

Instead of collecting elements into a list, we **count them**.

So value becomes:

```
Long
```

---

# 5️⃣ Grouping Process

Input stream:

```
[
consonants,
vowels,
consonants,
consonants,
vowels,
consonants,
vowels,
consonants,
consonants,
consonants
]
```

Counting:

|key|count|
|---|---|
|vowels|3|
|consonants|7|

---

# 6️⃣ Final Result

```java
{
vowels=3,
consonants=7
}
```

Type:

```java
Map<String, Long>
```

---

# 7️⃣ Mermaid Pipeline Diagram

```mermaid
flowchart LR

A[String Hello World]

A --> B[s.chars()]
B --> C[IntStream of ASCII values]

C --> D[filter Character.isLetter]

D --> E[H e l l o W o r l d]

E --> F[mapToObj]

F --> G[consonants vowels consonants ...]

G --> H[groupingBy identity]

H --> I[vowels = 3]
H --> J[consonants = 7]
```

---

# 8️⃣ Data Type at Each Step (Very Important)

|Step|Return Type|
|---|---|
|`s.chars()`|`IntStream`|
|`filter()`|`IntStream`|
|`mapToObj()`|`Stream<String>`|
|`collect()`|`Map<String, Long>`|

---

# 9️⃣ Interview Trick Question

**Why use `mapToObj()` here?**

Because

```
IntStream cannot use groupingBy
```

`groupingBy` works on **object streams**, not primitive streams.

So we convert:

```
IntStream → Stream<String>
```

---

If you want, I can also show you a **much more powerful version of this problem** using:

```
partitioningBy()
```

which solves this **in one line and is a very famous stream interview question.**