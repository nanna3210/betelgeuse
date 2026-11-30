---
notion_page_id: 3f5db6aa-17a8-8109-9c55-f60f043cb483
---
Exactly, Nav — in a **single-threaded context**, that’s the expected behavior:

- If you `put(5, "Data A")` and then `put(5, "Data B")`, the second call finds the existing node with key 5 and simply **replaces the value**.
- When you later call `get(5)`, you’ll get `"Data B"` — the most recent value.

---

### 🧩 Why concurrency breaks this

The issue arises only when **two threads do this at the same time**:

1. **Thread 1** checks bucket 10 → sees empty (or hasn’t yet seen Thread 2’s insert).
2. **Thread 2** checks bucket 10 → also sees empty.
3. Both insert new nodes instead of replacing.
4. One node’s pointer gets overwritten → that node is lost.

So instead of a clean “replace,” you get a race condition where:

- Sometimes you’ll see `"Data B"` (last write wins).
- Sometimes you’ll lose `"Data A"` entirely (node disconnected).
- In extreme cases, the bucket chain gets corrupted (leading to nulls or infinite loops).

---

### ✅ Key Insight

- **Expected behavior (safe, single-threaded):** duplicate keys → latest value replaces old one.
- **Concurrent unsynchronized puts:** replacement logic breaks because both threads think the bucket is empty → they insert instead of replace → corruption.

---

So yes, under normal circumstances you should always get `"Data B"` when retrieving key 5. The _problem_ is that in concurrent scenarios, the internal structure can get corrupted, and you may not reliably get the latest value — sometimes you’ll get `null`, sometimes the wrong value, or even hang in an infinite loop.

Would you like me to show a **timeline diagram** of Thread 1 and Thread 2’s steps side‑by‑side (expected replace vs actual race condition), so you can visually compare why the outcome diverges?