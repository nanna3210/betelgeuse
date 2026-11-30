---
notion_page_id: 3f5db6aa-17a8-81e5-9bd3-c7a2bbdd3a11
---
Good question, Nanna. Let’s build a **clear example** using exactly what you asked:

- `groupingBy(classifier, mapFactory, downstream)`
    
- `mapFactory → LinkedHashMap`
    
- `downstream → mapping()`
    

We will also explain **why and when this is useful**.

---

# 1️⃣ Method Signature

```java
groupingBy(
    classifier,
    mapFactory,
    downstream
)
```

### Parameters

|Parameter|Purpose|
|---|---|
|classifier|determines group key|
|mapFactory|decides which Map implementation to use|
|downstream|how elements inside each group are collected|

---

# 2️⃣ Example Problem

We have a list of names.

```java
List<String> names =
        List.of("Alice","bob","Charlie","diana","Bob","alice");
```

Goal:

```
group by length
store only uppercase names
preserve insertion order
```

---

# 3️⃣ Code Example

```java
Map<Integer, List<String>> result =
        names.stream()
             .collect(Collectors.groupingBy(
                     String::length,               // classifier
                     LinkedHashMap::new,           // mapFactory
                     Collectors.mapping(           // downstream
                             String::toUpperCase,
                             Collectors.toList()
                     )
             ));

result.forEach((k,v) -> System.out.println(k + " -> " + v));
```

---

# 4️⃣ Output

```
5 -> [ALICE, DIANA, ALICE]
3 -> [BOB, BOB]
7 -> [CHARLIE]
```

---

# 5️⃣ What Each Part Does

## 1️⃣ Classifier

```java
String::length
```

Produces the key.

```
Alice → 5
bob → 3
Charlie → 7
diana → 5
Bob → 3
alice → 5
```

---

## 2️⃣ Map Factory

```java
LinkedHashMap::new
```

Creates:

```
LinkedHashMap
```

Why?

Because `LinkedHashMap` **preserves insertion order**.

Default `groupingBy()` uses:

```
HashMap
```

which **does NOT guarantee order**.

---

## 3️⃣ Downstream Collector

```java
Collectors.mapping(String::toUpperCase, Collectors.toList())
```

This means:

```
take each element
convert it
collect into list
```

Process

```
Alice → ALICE
bob → BOB
Charlie → CHARLIE
```

---

# 6️⃣ Step-by-Step Flow

```
Stream
 │
 ▼
classifier (length)
 │
 ▼
create LinkedHashMap
 │
 ▼
downstream mapping → toUpperCase
 │
 ▼
collect into list
```

Final map:

```
5 → [ALICE, DIANA, ALICE]
3 → [BOB, BOB]
7 → [CHARLIE]
```

---

# 7️⃣ Visual Flow

```
Stream Elements
│
├─ Alice
├─ bob
├─ Charlie
├─ diana
├─ Bob
└─ alice
      │
      ▼
classifier → length
      │
      ▼
LinkedHashMap created
      │
      ▼
mapping → toUpperCase
      │
      ▼
List collector
```

---

# 8️⃣ Why This Pattern Is Powerful

Because we can **transform elements inside groups**.

Example transformations:

```
mapping()
flatMapping()
filtering()
counting()
summarizing()
```

Example:

```
department → employee names
city → person ages
country → salaries
```

---

# 9️⃣ Real Enterprise Example

Group employees by department and collect their **names only**.

```java
Map<String,List<String>> map =
        employees.stream()
                 .collect(Collectors.groupingBy(
                        Employee::getDepartment,
                        LinkedHashMap::new,
                        Collectors.mapping(
                                Employee::getName,
                                Collectors.toList()
                        )
                 ));
```

Result

```
IT → [John, Alice]
HR → [Bob, Emma]
Finance → [David]
```

---

# 🔟 Interview Answer

`groupingBy(classifier,mapFactory,downstream)` allows:

1️⃣ grouping elements by a key  
2️⃣ choosing the **map implementation**  
3️⃣ applying a **collector inside each group**

Example:

```java
groupingBy(
    String::length,
    LinkedHashMap::new,
    mapping(String::toUpperCase, toList())
)
```

Produces:

```
LinkedHashMap<Integer,List<String>>
```

---

✅ Since you’re going deep into streams, the **next concept that unlocks advanced stream problems** is:

### 🔥 `flatMapping()` inside `groupingBy`

Example:

```
department → all employee skills
```

This is **very common in enterprise projects and interviews**.