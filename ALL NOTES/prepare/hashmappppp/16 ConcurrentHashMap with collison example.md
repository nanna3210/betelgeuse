---
notion_page_id: 3f5db6aa-17a8-816a-874c-d3f4f01698ff
---
Alright, Nav — let’s carefully walk through your scenario with **ConcurrentHashMap** when two different keys (`5` and `23`) both hash to the same bucket (say bucket 10).

---

## 🧩 Step‑by‑Step Behavior

1. **Thread 1 → `put(5, "Data A")`**
    
    - Computes hash → bucket 10.
    - Sees bucket head is `null`.
    - Uses **CAS (Compare‑And‑Swap)** to atomically insert node `(5, "Data A")`.
    - CAS succeeds → node becomes the head of bucket 10.
2. **Thread 2 → `put(23, "Data B")`**
    
    - Computes hash → also bucket 10 (collision).
    - Sees bucket head is **not null** (Thread 1’s node is already there).
    - CAS fails (because expected `null` but found a node).
    - Thread 2 retries by acquiring a **bucket‑level lock**.
    - Traverses bucket chain:
        - Finds no existing node with key 23.
        - Appends new node `(23, "Data B")` to the chain.
3. **Final Bucket State**
    
    ```
    Bucket 10 → Node(key=5, value="Data A") → Node(key=23, value="Data B")
    ```
    
    - Both entries are preserved.
    - No corruption, no lost nodes.

---

## ⚙️ Why This Works

- **CAS fast path**: Thread 1 inserts into empty bucket without locking.
- **Lock fallback**: Thread 2 detects collision, locks bucket, safely links its node.
- **Guarantee**: Even though both keys collide into the same bucket, the chain is correctly maintained.

---

## 🧠 Key Insight

- In `HashMap`, this scenario could corrupt the chain (pointer overwrites).
- In `ConcurrentHashMap`, CAS + bucket‑level lock ensures:
    - No lost entries.
    - No infinite loops.
    - Correct replacement if keys are equal, or safe chaining if keys differ.

---

✅ In short: With two different keys colliding into the same bucket, `ConcurrentHashMap` first tries CAS for the empty case, then safely locks and appends for collisions. The result is a proper linked chain with both values intact.

Would you like me to **draw a diagram showing bucket 10 evolving from empty → CAS insert (key 5) → lock + append (key 23)**, so you can visually see how both nodes coexist safely?