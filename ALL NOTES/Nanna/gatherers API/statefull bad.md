---
notion_page_id: 3f5db6aa-17a8-8104-b879-e046b20ecdac
---
### Stateful Example (BAD in Streams)

List<Integer> result = new ArrayList<>();

stream.forEach(x -> {
    if (x % 2 == 0) {
        result.add(x);
    }
});

Why bad?

- External mutable state
    
- Breaks parallelism
    
- Non-deterministic behavior
Great question — this is a classic “why not mutate external state inside a stream” issue. Let’s unpack it clearly:

---

### The code

```java
List<Integer> result = new ArrayList<>();

stream.forEach(x -> {
    if (x % 2 == 0) {
        result.add(x);
    }
});
```

At first glance, it looks fine: you’re filtering even numbers and adding them to a list. But in the world of **Java Streams**, this is considered _bad practice_. Here’s why:

---

### 🚫 Problems

1. **External mutable state**
    
    - You’re modifying `result` (a list outside the stream) inside the stream pipeline.
    - Streams are designed to be _functional_ — no side effects, just transformations.
    - Mutating external state breaks that principle and makes the code harder to reason about.
2. **Breaks parallelism**
    
    - If you switch to `parallelStream()`, multiple threads will call `result.add(x)` at the same time.
    - `ArrayList` is **not thread-safe**, so concurrent modifications can corrupt the list or throw exceptions.
    - This defeats one of the main benefits of streams: easy parallelization.
3. **Non-deterministic behavior**
    
    - Even if you use a thread-safe collection (like `ConcurrentLinkedQueue`), the order of insertion may vary.
    - You lose determinism: the results may differ depending on timing and thread scheduling.
    - Debugging becomes painful because the output can change run-to-run.

---

### ✅ The right way

Instead of mutating external state, use **stream collectors**:

```java
List<Integer> result = stream
    .filter(x -> x % 2 == 0)   // keep only even numbers
    .toList();                 // collect into a list
```

or with `Collectors` (pre-Java 16):

```java
List<Integer> result = stream
    .filter(x -> x % 2 == 0)
    .collect(Collectors.toList());
```

- No external mutation.
- Works safely with parallel streams.
- Deterministic and clean.

---

### 🔑 Summary

- **Bad**: `forEach` + external mutation → side effects, unsafe in parallel, unpredictable.
- **Good**: use `filter` + `collect` → functional, safe, deterministic.

---

Would you like me to also show you a **thread-safe alternative** (like using `ConcurrentLinkedQueue`) just to illustrate how it behaves, even though it’s still not recommended compared to collectors?