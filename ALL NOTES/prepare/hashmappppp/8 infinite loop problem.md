---
notion_page_id: 3f5db6aa-17a8-817b-9d90-d02c18868406
---
Let’s unpack the **infinite loop problem** that can occur when multiple threads modify a `HashMap` simultaneously — this is one of the most infamous concurrency bugs in older Java versions (especially before Java 8).

---

### 🧩 How the Infinite Loop Happens

1. **Two threads trigger a resize at the same time**
    
    - When the load factor threshold is exceeded, `HashMap` doubles its capacity and rehashes all entries.
    - Each thread starts copying nodes from the old table to the new one.
2. **Both threads rehash the same bucket concurrently**
    
    - Each thread reads the same linked list of nodes.
    - While copying, they update the `next` pointers differently.
    - One thread reverses part of the list while the other still traverses it.
3. **Pointers get miswired**
    
    - A node’s `next` pointer ends up pointing back to a previous node instead of `null`.
    - The bucket’s linked list becomes **circular** — the last node points back to the first.
4. **Iteration or lookup**
    
    - When you iterate over the map or call `get()`, the traversal follows the `next` pointers.
    - Because the list is circular, traversal never reaches `null`.
    - The thread loops forever → **infinite loop**.

---

### ⚙️ Visual Concept

Imagine bucket 10 like this before corruption:

```
A → B → C → null
```

After concurrent resize:

```
A → B → C → A  (C.next points back to A)
```

Now, any traversal starting at A will go A → B → C → A → B → C → A … forever.

---

### 🧠 Why It’s Dangerous

- The JVM hangs when iterating or resizing.
- CPU usage spikes.
- The map becomes unusable.
- Debugging is extremely hard because the corruption is nondeterministic — it depends on timing.

---

### ✅ Prevention

- Never use plain `HashMap` in concurrent contexts.
- Use **`ConcurrentHashMap`**, which uses segment locks and avoids pointer races.
- Or synchronize externally around all map operations.

---

In short: **infinite loops occur when concurrent resizes cause circular links in bucket chains — the traversal never reaches `null`, so iteration never ends.**

Would you like me to show a **diagram of the circular bucket chain** (normal vs corrupted) so you can visualize how the loop forms?