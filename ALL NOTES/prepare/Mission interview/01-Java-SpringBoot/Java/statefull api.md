---
notion_page_id: 3f5db6aa-17a8-8145-ad5d-f73a4e1f384c
---
Perfect. This is **exactly** the right place to start.  
We’ll go **slow, precise, and honest**, because **statefulness is the core idea behind Gatherers**.

---

# 1️⃣ Stateless vs Stateful Operations (Streams Mental Model)

## First: the **one-sentence rule**

> **A stateless operation does NOT remember anything about previous elements.  
> A stateful operation DOES.**

That’s it. Everything else is a consequence of this.

---

## 🟢 Stateless Operations

### Definition

A **stateless operation** processes **each element independently**.

- No memory
    
- No shared data
    
- No dependency on order or previous elements
    

### Examples

```java
stream.map(x -> x * 2)
stream.filter(x -> x > 10)
stream.map(String::toUpperCase)
```

### What happens internally?

For each element:

```
input → operation → output
```

No element ever “knows” another element existed.

### Visualization

```
1 → map → 2
2 → map → 4
3 → map → 6
```

Each element lives in isolation.

---

## 🧠 Why Stateless Is Powerful

Stateless operations are:

- **Thread-safe by nature**
    
- **Perfect for parallel streams**
    
- **Easy to optimize**
    
- **Predictable**
    

That’s why:

```java
list.parallelStream().map(...)
```

just works.

---

## 🔴 Stateful Operations

### Definition

A **stateful operation** must **remember something** while processing elements.

Examples of “memory”:

- Previous element
    
- Count so far
    
- Accumulated value
    
- Buffer of elements
    

### Conceptual example

> “Emit every 3 elements as a group”

You **cannot** do this without memory.

---

### Stateful Example (BAD in Streams)

```java
List<Integer> result = new ArrayList<>();

stream.forEach(x -> {
    if (x % 2 == 0) {
        result.add(x);
    }
});
```

Why bad?

- External mutable state
    
- Breaks parallelism
    
- Non-deterministic behavior
    

---

### Another Stateful Example

```java
AtomicInteger counter = new AtomicInteger();

stream.map(x -> counter.incrementAndGet() + ":" + x)
```

❌ This is **stateful**  
❌ Order-dependent  
❌ Unsafe in parallel streams

---

## 🧨 Hidden Stateful Operations (IMPORTANT)

Some operations **look** stateless but aren’t.

### `distinct()`

```java
stream.distinct()
```

Why stateful?

- Must remember **all previously seen elements**
    

### `sorted()`

```java
stream.sorted()
```

Why stateful?

- Needs **all elements before emitting any**
    

### `limit()` / `skip()`

```java
stream.limit(5)
```

Why stateful?

- Needs to count elements
    

📌 **Rule**:

> If an operation must **look at more than one element**, it’s stateful.

---

## 🧩 Streams API Design Choice (Very Important)

Java Streams:

- Allow **stateless intermediate ops**
    
- Allow **some controlled stateful ops** (like `distinct`, `sorted`)
    
- **FORBID user-defined stateful intermediate ops**
    

Why?

---

## 💥 Why User-Defined Stateful Ops Are Forbidden

Consider this:

```java
int sum = 0;

stream.map(x -> {
    sum += x;
    return sum;
});
```

### What breaks?

1. Parallel execution
    
2. Ordering guarantees
    
3. Laziness
    
4. Determinism
    

Streams **cannot reason** about your custom state.

So Java says:

> “Fine, we’ll allow state — but only if _we_ control it.”

This is the **exact gap** Gatherers fill.

---

## 🧠 Key Mental Shift (Very Important)

|Streams|Gatherers|
|---|---|
|Stateless by default|Stateful by design|
|State = dangerous|State = explicit|
|Hidden lifecycle|Explicit lifecycle|
|Hard to reason|Predictable|

---

## ⚠️ Interview Trap Question

**Q:** Is `reduce()` stateful?

**Answer:**

- Conceptually yes (it accumulates state)
    
- Implementation-wise safe because:
    
    - State is local
        
    - Controlled by Stream engine
        

---

## 🧪 Thought Exercise (Answer in your head)

Which are stateful?

1. `map(x -> x + 1)`
    
2. `filter(x -> x > 10)`
    
3. `distinct()`
    
4. `sorted()`
    
5. `peek(System.out::println)`
    
6. `limit(3)`
    

✔️ Stateful: **3, 4, 6**  
(`peek` is stateless but dangerous)

---

## 🔥 Why This Matters for Gatherers

Gatherers:

- Allow **custom state**
    
- With **controlled lifecycle**
    
- Without breaking Streams guarantees
    

👉 Next topic naturally becomes:

## ➡️ **Intermediate vs Terminal Operations**

Because Gatherers are **stateful intermediate operations** — something Java Streams could not safely offer before.

---

### Your move

Say **“Next”** and we’ll go to:

👉 **Intermediate vs Terminal Operations (and why Collectors are terminal-only)**