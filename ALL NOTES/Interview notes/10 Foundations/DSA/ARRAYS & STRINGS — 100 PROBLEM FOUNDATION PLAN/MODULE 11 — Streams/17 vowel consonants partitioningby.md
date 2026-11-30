---
notion_page_id: 3f5db6aa-17a8-81a9-a5f1-e0c8499a8fd4
---
Great. This problem is actually **more naturally solved using `Collectors.partitioningBy()`** instead of `groupingBy()`.

Why? Because we are dividing elements into **two groups only**:

- vowels
    
- consonants
    

Whenever the result is **true/false classification**, `partitioningBy` is the best collector.

---

# 1️⃣ `partitioningBy` Solution

```java
String s = "Hello World";
String vowels = "aeiouAEIOU";

Map<Boolean, Long> result =
        s.chars()
         .filter(Character::isLetter)
         .mapToObj(c -> (char) c)
         .collect(Collectors.partitioningBy(
                 c -> vowels.indexOf(c) >= 0,
                 Collectors.counting()
         ));

System.out.println(result);
```

---

# 2️⃣ Output

```text
{true=3, false=7}
```

Meaning:

|key|meaning|count|
|---|---|---|
|true|vowels|3|
|false|consonants|7|

---

# 3️⃣ Stream Pipeline Explanation

### Step 1 — `s.chars()`

Returns:

```
IntStream
```

ASCII values of characters.

```
[72,101,108,108,111,32,87,111,114,108,100]
```

---

### Step 2 — `filter(Character::isLetter)`

Removes space.

```
H e l l o W o r l d
```

Still:

```
IntStream
```

---

### Step 3 — `mapToObj(c -> (char)c)`

Convert int → char.

```
Stream<Character>
```

Stream now:

```
[H,e,l,l,o,W,o,r,l,d]
```

---

### Step 4 — `partitioningBy`

Signature:

```java
partitioningBy(
    Predicate<T> predicate,
    Collector downstream
)
```

Parameters:

|parameter|role|
|---|---|
|predicate|decides **true or false bucket**|
|downstream|what to do with elements|

---

### Predicate

```java
c -> vowels.indexOf(c) >= 0
```

Meaning:

```
if character is vowel → true
else → false
```

---

### Downstream

```java
Collectors.counting()
```

Instead of storing elements, we **count them**.

---

# 4️⃣ Partition Process (Dry Run)

Stream:

```
[H,e,l,l,o,W,o,r,l,d]
```

Check vowel condition:

|char|vowel?|bucket|
|---|---|---|
|H|no|false|
|e|yes|true|
|l|no|false|
|l|no|false|
|o|yes|true|
|W|no|false|
|o|yes|true|
|r|no|false|
|l|no|false|
|d|no|false|

Counting:

```
true  → 3
false → 7
```

---

# 5️⃣ Mermaid Diagram

```mermaid
flowchart LR

A["Hello World"] --> B[s.chars()]
B --> C[filter letters]
C --> D[mapToObj char]

D --> E{Is Vowel?}

E -->|true| F[vowel bucket]
E -->|false| G[consonant bucket]

F --> H[count = 3]
G --> I[count = 7]
```

---

# 6️⃣ Result Map Structure

```
Map<Boolean, Long>
```

```
true  → vowels
false → consonants
```

```
{
true=3,
false=7
}
```

---

# 7️⃣ Why `partitioningBy` is Better Here

|groupingBy|partitioningBy|
|---|---|
|works for many groups|only two groups|
|key can be anything|key is boolean|
|slower|slightly faster|

Use when classification is:

```
YES / NO
TRUE / FALSE
PASS / FAIL
ADULT / MINOR
```

---

# 8️⃣ Real-World Example

Example: **pass / fail students**

```java
Map<Boolean,List<Student>> result =
students.stream()
        .collect(Collectors.partitioningBy(
                s -> s.getMarks() >= 40
        ));
```

Result:

```
true  → passed students
false → failed students
```

---

# 9️⃣ Interview Insight

Many interviewers expect you to recognize:

```
Two groups → partitioningBy
Multiple groups → groupingBy
```

---

If you'd like, I can also show you something **very powerful about `partitioningBy`** that most developers don't know:

### The **3 advanced patterns** of `partitioningBy` used in interviews and production code.