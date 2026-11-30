---
notion_page_id: 3f5db6aa-17a8-8113-8275-c996fef6a621
---
Perfect, Nav — you’ve nailed the intuition. Let’s break down **CAS (Compare-And-Swap)** in the context of `ConcurrentHashMap` and why threads “expect null” before inserting.

---

## 🧩 What CAS Is

- **CAS = Compare-And-Swap** is a low-level atomic CPU instruction.
- It works like this:
    1. A thread reads a memory location (say, bucket head).
    2. It compares the current value with an expected value (often `null`).
    3. If the current value matches the expectation, it atomically swaps in the new value.
    4. If not, the CAS fails — the thread retries or falls back to locking.

This is **lock-free synchronization**: no heavy locks, just atomic hardware guarantees.

---

## ⚙️ How It Works in `ConcurrentHashMap`

Imagine two threads both trying to `put(5, "Data A")` and `put(5, "Data B")` into bucket 10:

1. **Thread 1**
    
    - Expects bucket head = `null`.
    - CAS succeeds → inserts node `(5, Data A)`.
2. **Thread 2**
    
    - Expects bucket head = `null`.
    - But now bucket head = `(5, Data A)`.
    - CAS fails → Thread 2 retries.
3. **Retry Path**
    
    - Thread 2 sees bucket head is not `null`.
    - It acquires a **bucket-level lock**.
    - Finds existing node with key 5.
    - Replaces value with `"Data B"`.

Result: **no corruption, no lost nodes**. The latest value wins safely.

---

## 🧠 Why This Is Powerful

- **Fast path:** CAS handles simple cases (empty bucket insert) without locks.
- **Safe path:** If CAS fails, fallback to fine-grained lock ensures correctness.
- **No overwrites:** Unlike `HashMap`, pointers aren’t blindly overwritten.
- **No infinite loops:** Resize and rehash are carefully synchronized.

---

### ✅ Key Insight

When you read “every thread expects a value `null`,” that’s describing the **CAS fast path**:

- If bucket is empty → CAS insert.
- If bucket is not empty → CAS fails → retry with lock.

This hybrid approach (CAS + bucket-level lock) is what makes Java 8+ `ConcurrentHashMap` both **fast** and **safe** under concurrency.

---

Would you like me to **draw a diagram showing CAS flow** — one branch where CAS succeeds (empty bucket) and one branch where CAS fails (non-null bucket → lock → replace)? That would make the retry logic crystal clear.