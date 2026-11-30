---
notion_page_id: 3f5db6aa-17a8-81cb-8d80-cad81cb0907e
---
Great point, Nav — let’s break down **how multiple threads corrupt a `HashMap`** when they modify it without synchronization.

---

## 🧩 What Happens Internally

`HashMap` is **not thread-safe**. When multiple threads call `put()` or `resize()` at the same time:

1. **Concurrent `put()`**
    
    - Two threads compute the same bucket index.
    - Both try to insert nodes into the same linked list.
    - Without locks, one thread’s pointer updates can overwrite the other’s.
    - Result → lost entries, broken links, or infinite loops.
2. **Concurrent `resize()`**
    
    - When load factor exceeds threshold, `HashMap` doubles capacity and rehashes entries.
    - If two threads trigger resize simultaneously:
        - Buckets can be copied inconsistently.
        - Some entries may be lost or duplicated.
        - Internal table pointers can become corrupted.
    - Worst case → infinite loop during traversal.

---

## ⚠️ Example of Corruption

```java
Map<Integer, String> map = new HashMap<>();

Runnable task = () -> {
    for (int i = 0; i < 1000; i++) {
        map.put(i, "val" + i);
    }
};

Thread t1 = new Thread(task);
Thread t2 = new Thread(task);

t1.start();
t2.start();
t1.join();
t2.join();

System.out.println(map.size()); // ❌ Often < 2000
```

- Expected size = 2000.
- Actual size < 2000 because entries were overwritten or lost due to race conditions.

---

## 🧠 Key Insight

- **HashMap corruption happens because internal structures (buckets, linked lists, trees) are modified without synchronization.**
- Multiple threads can:
    - Break the linked list/tree structure.
    - Lose entries during resize.
    - Cause infinite loops in traversal.

---

## ✅ Solutions

- Use **`ConcurrentHashMap`** for thread-safe operations.
- Or wrap with `Collections.synchronizedMap(new HashMap<>())` (less efficient).
- Or manage synchronization manually (locks).

---

So in short: **multiple threads corrupt `HashMap` because unsynchronized pointer updates and resizes break its internal bucket structure, leading to lost data, duplicates, or infinite loops.**

Would you like me to **draw a diagram showing two threads inserting into the same bucket simultaneously, where one overwrites the other’s pointer, causing lost entries**? That would make the corruption visually obvious.

Here’s the diagram you asked for — it shows how **multiple threads modifying a `HashMap` at the same time** can corrupt its internal bucket structure:

[Image is ready above]
![bco.64a1c3c9-7071-4c63-9565-213ba3f6eb01.png](.assets/obsidian-1796022676920/prepare-BCO.64a1c3c9-7071-4c63-9565-213ba3f6eb01.png)
---

### 🧩 Explanation of the Diagram

- **Thread 1** and **Thread 2** both try to `put()` into the same bucket simultaneously.
- Each thread updates the linked list pointers differently.
- Because there’s no synchronization, one thread’s pointer overwrites the other’s.

---

### ⚠️ Results

1. **Lost Entry**
    
    - One of the inserted nodes becomes unreachable because its link was overwritten.
    - The data is effectively gone from the map.
2. **Corrupted Link → Infinite Loop**
    
    - If pointers are miswired (e.g., a node points back to itself), iteration over the map can get stuck in an endless cycle.
    - This is why old Java versions sometimes threw `ConcurrentModificationException` or hung forever when iterating a corrupted `HashMap`.

---

### ✅ Key Takeaway

- `HashMap` is **not thread-safe**.
- Concurrent modifications can cause **lost data, corrupted structure, or infinite loops**.
- Always use **`ConcurrentHashMap`** or proper synchronization when multiple threads access the map.

---

Here’s what’s happening in that diagram when **two threads with the same key (say key = 5)** both map to **bucket 10** and try to insert their values simultaneously.

---

### 🧩 Step‑by‑Step Breakdown

1. **Both threads compute the same hash**
    
    ```java
    int hash = key.hashCode();
    int bucketIndex = (hash & (table.length - 1)); // → 10
    ```
    
    So both threads decide: “I’ll insert into bucket 10.”
    
2. **Thread 1 starts its `put()`**
    
    - It creates a new node: `Node(key=5, value="Data A", next=null)`.
    - It reads the current head of bucket 10 (say it’s `null`).
    - It sets the new node as the head.
3. **Thread 2 runs at the same time**
    
    - It also creates a node: `Node(key=5, value="Data B", next=null)`.
    - It reads the same bucket head (still `null`, because Thread 1 hasn’t finished linking yet).
    - It sets its node as the head too.
4. **Race condition**
    
    - Thread 1 writes its node pointer first.
    - Thread 2 overwrites that pointer immediately afterward.
    - The link from Thread 1’s node is lost — its `next` pointer never gets updated.
    - The bucket now points only to Thread 2’s node (`Data B`), and Thread 1’s node becomes unreachable.

---

### ⚠️ Why One Value Shows `null`

In the corrupted structure:

- The overwritten node (`Data A`) is disconnected — its `next` pointer is `null`, and no bucket points to it.
- When you iterate or retrieve, the map sees only the last written node (`Data B`).
- The lost node behaves as if it never existed, hence the “null” result when you try to get its value.

---

### 🧠 Key Insight

Because `HashMap` doesn’t synchronize internal pointer updates:

- **Thread 1’s link** gets overwritten by **Thread 2’s link**.
- The bucket chain breaks.
- One value disappears (`null` on lookup), or worse, the chain loops infinitely if pointers cross incorrectly.

Great question, Nav — let’s dry‑run both cases carefully so you see why **single‑thread HashMap** is safe but **multi‑thread unsynchronized HashMap** can corrupt.

---

## 🔹 Case 1: Single Thread Insert

Suppose you insert into the same bucket sequentially:

```java
map.put(5, "A");
map.put(7, "B"); // assume hash collision → same bucket
```

- Bucket[5] initially empty.
- After first put: `Bucket[5] → Node(5,"A") → null`.
- After second put: HashMap links new node in front:  
    `Bucket[5] → Node(7,"B") → Node(5,"A") → null`.

✅ Both entries are preserved.  
Because operations are atomic in a single thread, the linked list structure is consistent.

---

## 🔹 Case 2: Multi‑Thread Insert (Race Condition)

Two threads run `put()` at the same time:

- **Thread 1**: builds `Node(5,"A")`, sets `next=null`.
- **Thread 2**: builds `Node(7,"B")`, sets `next=null`.
- Both read bucket head as `null` before either has written.
- Thread 1 writes head → `Bucket[5] → Node(5,"A")`.
- Thread 2 immediately overwrites head → `Bucket[5] → Node(7,"B")`.

⚠️ Result: `"A"` is lost, because Thread 2 didn’t link its node to Thread 1’s node.  
This corruption only happens with **concurrent unsynchronized puts**.

---

## 🔹 Case 3: Infinite Loop During Resize

This is the nastier one. Let’s dry‑run:

1. HashMap decides to resize (say from 16 → 32 buckets).
2. Thread 1 starts rehashing bucket chain:  
    `Node(13,"X") → Node(27,"Y") → null`.
3. Thread 2 also starts resize at the same time.
4. Both threads copy nodes into new table, but pointer rewiring overlaps:
    - Thread 1 sets `Node(27,"Y").next = Node(13,"X")` (wrong link).
    - Thread 2 also manipulates `next` pointers.
5. Final structure:  
    `Bucket[15] → Node(13,"X") → Node(27,"Y") → Node(13,"X") …`

⚠️ Now the chain is circular.

- Any traversal like `while(node != null)` never terminates.
- Iteration or `get()` hangs forever.

---

## 🎯 Key Insight

- **Single thread**: safe, because each `put()` completes before the next starts.
- **Multi‑thread unsynchronized**: unsafe, because intermediate states overlap.
- **Resize race**: dangerous, because `next` pointers can be miswired into cycles.

---

So corruption doesn’t happen in single‑thread use — only when **multiple threads interleave pointer updates** without synchronization.

Would you like me to sketch a **visual diagram** showing how two threads rewire the same bucket chain during resize, leading to that circular loop? It makes the infinite loop case much easier to grasp.
Excellent observation, Nav — that subtle shift from **head insertion** to **tail insertion** in Java 8’s `HashMap` implementation is exactly what eliminated the infamous infinite‑loop bug. Let’s unpack it carefully.

---

## 🧩 Before Java 8 — Head Insertion

When a new node was added to a bucket, it was inserted **at the head** of the linked list:

```java
newNode.next = oldHead;
table[index] = newNode;
```

### 🔹 What went wrong

During a **resize**, multiple threads could rehash the same bucket concurrently:

- Each thread traversed the old list and built a new one by **reversing** node order (because of head insertion).
- If two threads interleaved, one might reverse part of the list while the other was still traversing it.
- The `next` pointers could end up pointing backward, forming a **cycle**:
    
    ```
    A → B → C → A
    ```
    
- Any traversal (`get()`, `iterator()`) would loop forever.

That’s the classic **infinite loop corruption**.

---

## 🧩 From Java 8 — Tail Insertion

Java 8 changed the insertion logic to **append at the tail** of the bucket chain:

```java
last.next = newNode;
```

### 🔹 Why this fixed it

- The node order is preserved during rehashing.
- Even if two threads resize concurrently, they don’t reverse the chain.
- The `next` pointers always move forward, so no circular links form.
- Combined with internal CAS (Compare‑And‑Swap) and bucket‑level synchronization, the structure stays consistent.

---

## ⚙️ Summary Table

|Version|Insertion Style|Risk|Result|
|---|---|---|---|
|**Pre‑Java 8**|Head insertion|High|Possible circular chain → infinite loop|
|**Java 8+**|Tail insertion|Low|Order preserved, no loop|

---

So the infinite loop happened because **head insertion reversed node order during concurrent resize**, and Java 8 fixed it by switching to **tail insertion**, ensuring stable pointer wiring.

Would you like me to show a **side‑by‑side visual** comparing head vs tail insertion pointer flow so you can see exactly how the reversal caused the loop?