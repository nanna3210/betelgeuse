---
notion_page_id: 3f5db6aa-17a8-81d9-bef8-eef080b1197b
---
Yes 👍 you are correct. Both **`distinct()`** and **converting to a `Set`** can remove duplicates in Java Streams. But they work a little differently internally and have slightly different use cases.


# 1. Using `distinct()` in Stream

`distinct()` is a **Stream intermediate operation** that removes duplicate elements.

### Code

```java
List<Integer> nums = Arrays.asList(5, 2, 8, 5, 9, 2, 3, 8, 1, 5);

List<Integer> result = nums.stream()
                           .distinct()
                           .toList();

System.out.println(result);
```

### Output

```
[5, 2, 8, 9, 3, 1]
```

### How it works

Internally `distinct()` uses a **HashSet** to track seen elements.

### Mermaid Diagram

```mermaid
flowchart LR
    A[List] -- .stream() --> B(Stream)
    B -- .distinct() --> C(Stream)
    C -- .collect() --> D[New Unique List]
```

### Important Property

✅ **Preserves encounter order**

So the result keeps the **original order**.

```
Input  : 5,2,8,5,9,2,3,8,1,5
Output : 5,2,8,9,3,1
```

---

# 2. Using `Set` to Remove Duplicates

Another way is converting the stream to a **Set**.

### Code

```java
List<Integer> nums = Arrays.asList(5, 2, 8, 5, 9, 2, 3, 8, 1, 5);

Set<Integer> result = nums.stream()
                          .collect(Collectors.toSet());

System.out.println(result);
```

### Possible Output

```
[1,2,3,5,8,9]
```

⚠ **Order is NOT guaranteed** because `HashSet` does not preserve insertion order.

---

# 3. If You Want Order + Set

Use **LinkedHashSet**

```java
Set<Integer> result = nums.stream()
                          .collect(Collectors.toCollection(LinkedHashSet::new));
```

Output

```
[5,2,8,9,3,1]
```

---

# 4. Comparison

|Method|Keeps Order|Type Returned|Internal Structure|
|---|---|---|---|
|`distinct()`|✅ Yes|Stream → List|HashSet internally|
|`Collectors.toSet()`|❌ No|Set|HashSet|
|`LinkedHashSet`|✅ Yes|Set|LinkedHashSet|

---

# 5. Real-World Example

Suppose you have duplicate **user IDs** from logs.

```java
List<Integer> userIds = List.of(10,10,20,30,20,40);
```

You want unique users.

```
distinct() → if order matters
Set → if only uniqueness matters
```

---

# 6. Interview-Ready Answer

**Question:** How does `distinct()` work in Java Streams?

**Answer:**  
`distinct()` is a stateful intermediate operation that removes duplicate elements from a stream. It uses the `equals()` method to determine duplicates and internally maintains a `HashSet` to track seen elements. It also preserves the encounter order of the stream.

---

# 7. When to Use Which

Use **`distinct()`** when:

- Working in **stream pipeline**
    
- Want to **preserve order**
    

Use **`Set`** when:

- You need a **Set result**
    
- Order doesn't matter
    

---

# 8. Common & Tricky Interview Questions

### 1️⃣ Is `distinct()` stateless?

❌ No  
It is a **stateful intermediate operation** because it remembers previous elements.

---

### 2️⃣ How does `distinct()` identify duplicates?

Using:

```
hashCode() + equals()
```

---

### 3️⃣ Does `distinct()` work on objects?

Yes.

```java
stream.distinct()
```

But objects must correctly implement:

```
equals()
hashCode()
```

---

### 4️⃣ Can we replace `distinct()` with `Set`?

Yes, but `distinct()` keeps **stream order**.

---

✅ If you want, I can also show you a **very powerful trick**:

**How to do `distinct` based on a field (like `distinct by id`) using streams** — this is a **very common interview question.**