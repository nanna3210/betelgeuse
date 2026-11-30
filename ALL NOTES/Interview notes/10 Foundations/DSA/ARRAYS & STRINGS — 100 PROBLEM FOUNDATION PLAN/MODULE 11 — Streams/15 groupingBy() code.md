---
notion_page_id: 3f5db6aa-17a8-81fb-972f-c017cd02ad62
---
Good question. To **master `Collectors.groupingBy()`**, you must understand its **3 parameters**.

Java provides **3 overloaded versions**:

```java
groupingBy(classifier)

groupingBy(classifier, downstream)

groupingBy(classifier, mapFactory, downstream)
```

Let’s explain them using **your anagram example**.

---

# 1️⃣ Your Current Code

```java
Map<String, List<String>> result =
        words.stream()
             .collect(Collectors.groupingBy(word -> {
                 char[] chars = word.toCharArray();
                 Arrays.sort(chars);
                 return new String(chars);
             }));
```

---

# 2️⃣ Parameter 1 — Classifier (Key Generator)

### What it does

The **classifier function** decides **which key each element belongs to**.

Definition:

```java
Function<T, K> classifier
```

Meaning:

```
Input element  →  Key
```

### In your example

```java
word -> sortedWord
```

Example:

|Word|Sorted Key|
|---|---|
|eat|aet|
|tea|aet|
|ate|aet|
|tan|ant|
|nat|ant|
|bat|abt|

So **key = sorted string**

Final keys:

```
aet
ant
abt
```

---

# 3️⃣ Parameter 2 — Downstream Collector

The **downstream collector decides what to do with grouped elements**.

Default downstream is:

```java
Collectors.toList()
```

So this:

```java
groupingBy(classifier)
```

Internally becomes:

```java
groupingBy(classifier, Collectors.toList())
```

Meaning:

```
group elements → collect them into List
```

Result type:

```
Map<Key, List<Value>>
```

In your case:

```
Map<String, List<String>>
```

---

# 4️⃣ Parameter 3 — Map Factory

The **mapFactory decides what type of Map should be created**.

Default:

```
HashMap
```

Example:

```java
groupingBy(classifier, HashMap::new, downstream)
```

But you could use:

```java
TreeMap
LinkedHashMap
ConcurrentHashMap
```

Example:

```java
Map<String,List<String>> map =
    words.stream()
         .collect(Collectors.groupingBy(
             word -> sorted(word),
             TreeMap::new,
             Collectors.toList()
         ));
```

Now result becomes **sorted by keys**.

---

# 5️⃣ Complete Version (All Parameters)

```java
Map<String, List<String>> result =
        words.stream()
             .collect(Collectors.groupingBy(
                     word -> {
                         char[] chars = word.toCharArray();
                         Arrays.sort(chars);
                         return new String(chars);
                     },
                     HashMap::new,
                     Collectors.toList()
             ));
```

---

# 6️⃣ Mermaid Diagram (How groupingBy Works)

```mermaid
flowchart TD

A[Stream Elements] --> B[eat]
A --> C[tea]
A --> D[tan]
A --> E[ate]
A --> F[nat]
A --> G[bat]

B --> H[classifier → aet]
C --> H
E --> H

D --> I[classifier → ant]
F --> I

G --> J[classifier → abt]

H --> K[aet → eat tea ate]
I --> L[ant → tan nat]
J --> M[abt → bat]
```

---

# 7️⃣ Internal Working (Important)

`groupingBy()` internally works like this:

```java
Map<K,List<T>> map = new HashMap<>();

for(T element : stream){

    K key = classifier.apply(element);

    map.computeIfAbsent(key, k -> new ArrayList<>())
       .add(element);
}
```

---

# 8️⃣ Visual Understanding

```
classifier → decides KEY
downstream → decides VALUE collection
mapFactory → decides MAP type
```

Example result:

```
Map
│
├── aet → [eat, tea, ate]
├── ant → [tan, nat]
└── abt → [bat]
```

---

# 9️⃣ Real Interview Question

**Question**

What are the parameters of `Collectors.groupingBy()`?

**Answer**

`groupingBy()` has three parameters:

1. **Classifier Function**
    
    - Determines the key for grouping.
        
2. **Map Factory**
    
    - Specifies the type of Map to use.
        
3. **Downstream Collector**
    
    - Defines how grouped elements should be collected.
        

Signature:

```java
groupingBy(
    Function classifier,
    Supplier mapFactory,
    Collector downstream
)
```

---

# 🔟 Very Important Stream Pattern

Many interview problems use:

```java
groupingBy(classifier, downstream)
```

Examples:

### Counting

```java
groupingBy(String::length, counting())
```

### Mapping

```java
groupingBy(String::length, mapping(String::toUpperCase, toList()))
```

### Max element

```java
groupingBy(String::length, maxBy(Comparator.naturalOrder()))
```

---

If you want, I can also show you the **10 most powerful `groupingBy + downstream` patterns** that solve **80% of Java Stream interview questions**.