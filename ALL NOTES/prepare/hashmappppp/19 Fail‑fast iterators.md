---
notion_page_id: 3f5db6aa-17a8-8101-ae95-c5b0780cc08d
---
**Fail‑fast iterators in Java (like those in `ArrayList` and `HashMap`) immediately throw a `ConcurrentModificationException` if the collection is structurally modified while being iterated.** This mechanism is designed to prevent unpredictable behavior and data corruption by exposing problems as soon as they occur.

---

## 🔑 How Fail‑Fast Iterators Work

- **Structural modification** = adding, removing, or reordering elements in the collection (not just updating values).
- Collections maintain an internal counter called **`modCount`**.
- When you create an iterator, it stores the current `modCount`.
- On each `next()` call, the iterator compares the stored `modCount` with the collection’s current `modCount`.
    - If they differ → **`ConcurrentModificationException`** is thrown.
    - If they match → iteration continues safely.

---

## 📊 Example: ArrayList

```java
ArrayList<Integer> list = new ArrayList<>();
list.add(1); list.add(2); list.add(3);

Iterator<Integer> it = list.iterator();
while (it.hasNext()) {
    System.out.println(it.next());
    list.add(4); // ❌ Structural modification → Exception
}
```

- Output: prints `1`, then throws `ConcurrentModificationException`.

---

## 📊 Example: HashMap

```java
Map<String, String> map = new HashMap<>();
map.put("A", "Apple");
map.put("B", "Banana");

Iterator<String> it = map.keySet().iterator();
while (it.hasNext()) {
    System.out.println(map.get(it.next()));
    map.put("C", "Cherry"); // ❌ Exception
}
```

---

## ✅ Safe Modification During Iteration

- Using the **iterator’s own `remove()` method** is allowed:

```java
Iterator<Integer> it = list.iterator();
while (it.hasNext()) {
    if (it.next() == 2) {
        it.remove(); // ✅ Safe
    }
}
```

- Directly calling `list.remove()` instead of `it.remove()` will throw an exception.

---

## ⚖️ Fail‑Fast vs Fail‑Safe Iterators

|Feature|Fail‑Fast (ArrayList, HashMap)|Fail‑Safe (CopyOnWriteArrayList, ConcurrentHashMap)|
|---|---|---|
|**Modification detection**|Throws `ConcurrentModificationException`|No exception (iterates over a snapshot/clone)|
|**Underlying mechanism**|Uses `modCount` check|Works on a copy of the collection|
|**Performance**|Faster, less memory overhead|Slower, more memory (due to cloning)|
|**Use case**|Single‑threaded, predictable|Multi‑threaded, concurrent access|

---

## 🧠 Key Insight

- **Fail‑fast iterators** are about _early failure_: they don’t tolerate concurrent modifications because that could corrupt iteration.
- **Fail‑safe iterators** trade performance for safety: they iterate over a snapshot, so modifications don’t break iteration, but you may not see the latest state.

---

👉 Nav, since you’re exploring concurrency and collections, would you like me to **draw a Mermaid diagram** showing how `modCount` is checked during iteration (expected vs modified), so you can visualize why fail‑fast iterators throw exceptions?