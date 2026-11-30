---
notion_page_id: 3f5db6aa-17a8-81b1-92e7-d54b1ca6fd7a
---
Perfect, Nav — let’s go **step by step** through how a `HashMap` works internally when you create it and add a key–value pair. I’ll explain each stage, then show you a **Mermaid sequence diagram** and a **memory model diagram** so you can save them in Obsidian.

---

## 1️⃣ Creating a HashMap

```java
Map<String, String> map = new HashMap<>();
```

- Internally, a `HashMap` creates an **array of buckets** (default size = 16).
- Each bucket is initially `null`.
- Load factor = **0.75** → means when 75% of buckets are filled, the table will resize (double capacity).

---

## 2️⃣ Adding a Key–Value Pair

```java
map.put("Nav", "Odisha");
```

### Steps:

1. Compute `hashCode()` of `"Nav"`.  
    Example: `hash = "Nav".hashCode()`.
2. Apply **hash spreading** → `(hash ^ (hash >>> 16))`.
3. Calculate bucket index → `index = hash & (n - 1)` (where `n = 16` initially).
4. Check bucket at that index:
    - If empty → create new `Node(key, value, hash, next=null)`.
    - If not empty → collision handling (linked list or tree).

---

## 3️⃣ Collision Handling

- If another key maps to the same bucket index:
    - Compare keys → if equal, update value.
    - If different, chain nodes in a linked list.
- In Java 8+, if chain length > 8 → convert to **red–black tree** for faster lookup.

---

## 📊 Sequence Diagram: `put("Nav","Odisha")`

```mermaid
sequenceDiagram
    participant Client
    participant HashMap
    participant BucketArray
    participant Node

    Client->>HashMap: put("Nav","Odisha")
    HashMap->>HashMap: compute hashCode("Nav")
    HashMap->>HashMap: spread hash (xor shift)
    HashMap->>BucketArray: index = hash & (n-1)
    alt bucket empty
        BucketArray->>Node: create new Node("Nav","Odisha")
        Node-->>BucketArray: store at index
    else bucket occupied
        BucketArray->>Node: traverse linked list/tree
        Node-->>BucketArray: update or append
    end
    HashMap-->>Client: insertion complete
```

---

## 🧠 Memory Model Diagram (Initial + After Insert)

```mermaid
graph TD
    subgraph Heap
        BA[Bucket Array size: 16]
        BA --> B0[Bucket 0: null]
        BA --> B1[Bucket 1: null]
        BA --> B2[Bucket 2: Node key: Nav, value: Odisha]
        BA --> B3[Bucket 3: null]
        BA --> B4[Bucket 4: null]
        BA --> B5[Bucket 5: null]
        BA --> B6[Bucket 6: null]
        BA --> B7[Bucket 7: null]
        BA --> B8[Bucket 8: null]
        BA --> B9[Bucket 9: null]
        BA --> B10[Bucket 10: null]
        BA --> B11[Bucket 11: null]
        BA --> B12[Bucket 12: null]
        BA --> B13[Bucket 13: null]
        BA --> B14[Bucket 14: null]
        BA --> B15[Bucket 15: null]
    end


```

---

## 🔑 Key Insights

- **Initialization** → 16 buckets, all null.
- **Hashing** → spreads bits to reduce collisions.
- **Index calculation** → `hash & (n-1)` ensures index fits array size.
- **Load factor** → triggers resize when 75% full.
- **Collision handling** → linked list → tree if too many collisions.

---


```mermaid 
graph TD
    subgraph Heap
        BA[Bucket Array size: 16]
        BA --> B0[Bucket 0: null]
        BA --> B1[Bucket 1: null]
        BA --> B2[Bucket 2: Node key: Nav, value: Odisha]
        BA --> B3[Bucket 3: null]
        BA --> B4[Bucket 4: null]
        BA --> B5[Bucket 5: null]
        BA --> B6[Bucket 6: null]
        BA --> B7[Bucket 7: null]
        BA --> B8[Bucket 8: null]
        BA --> B9[Bucket 9: null]
        BA --> B10[Bucket 10: null]
        BA --> B11[Bucket 11: null]
        BA --> B12[Bucket 12: null]
        BA --> B13[Bucket 13: null]
        BA --> B14[Bucket 14: null]
        BA --> B15[Bucket 15: null]
    end

```



Perfect, Nav — let’s extend our HashMap memory model to show **multiple key–value pairs landing in different buckets**. We’ll keep it simple (no deep hashing math), just assume each key maps to a specific bucket index.

---

## ✅ HashMap Memory Model (After Adding 3 More Values)

Suppose we insert:

```java
map.put("Nav", "Odisha");   // lands in bucket 2
map.put("Alice", "Delhi");  // lands in bucket 5
map.put("Bob", "Mumbai");   // lands in bucket 7
map.put("Charlie", "Pune"); // lands in bucket 10
```

### Mermaid Diagram

```mermaid
graph TD
    subgraph Heap
        BA[Bucket Array size: 16]
        BA --> B0[Bucket 0: null]
        BA --> B1[Bucket 1: null]
        BA --> B2[Bucket 2: Node key: Nav, value: Odisha]
        BA --> B3[Bucket 3: null]
        BA --> B4[Bucket 4: null]
        BA --> B5[Bucket 5: Node key: Alice, value: Delhi]
        BA --> B6[Bucket 6: null]
        BA --> B7[Bucket 7: Node key: Bob, value: Mumbai]
        BA --> B8[Bucket 8: null]
        BA --> B9[Bucket 9: null]
        BA --> B10[Bucket 10: Node key: Charlie, value: Pune]
        BA --> B11[Bucket 11: null]
        BA --> B12[Bucket 12: null]
        BA --> B13[Bucket 13: null]
        BA --> B14[Bucket 14: null]
        BA --> B15[Bucket 15: null]
    end
```

---

## 🧠 What This Shows

- Each key–value pair is stored in a **bucket** determined by its hash.
- Buckets are independent slots in the array.
- If two keys land in the same bucket → collision handling (linked list/tree).
- Right now, all four keys landed in **different buckets**, so no collision yet.

---

👉 Next step: do you want me to **demonstrate a collision case** (e.g., another key also mapping to bucket 2, forming a linked list of nodes)? That’s the natural progression to see how HashMap handles conflicts.

Excellent, Nav — let’s now **demonstrate a collision case** in our HashMap. We’ll assume two different keys hash to the same bucket index (bucket 2). This shows how HashMap handles conflicts internally.

---

## ⚠️ Collision Example

```java
map.put("Nav", "Odisha");   // lands in bucket 2
map.put("Eve", "Kolkata");  // also lands in bucket 2 (collision)
```

### What happens:

1. `"Nav" → "Odisha"` is already stored in bucket 2.
2. `"Eve" → "Kolkata"` also maps to bucket 2.
3. HashMap checks:
    - If keys are equal → update value.
    - If keys differ → append new node to the bucket’s linked list.
4. Now bucket 2 contains a **chain of nodes**.

---

## ✅ HashMap Memory Model (Collision in Bucket 2)

```mermaid
graph TD
    subgraph Heap
        BA[Bucket Array size: 16]
        BA --> B0[Bucket 0: null]
        BA --> B1[Bucket 1: null]
        BA --> B2[Bucket 2: Node key: Nav, value: Odisha] --> N2[Next -> Node key: Eve, value: Kolkata]
        BA --> B3[Bucket 3: null]
        BA --> B4[Bucket 4: null]
        BA --> B5[Bucket 5: Node key: Alice, value: Delhi]
        BA --> B6[Bucket 6: null]
        BA --> B7[Bucket 7: Node key: Bob, value: Mumbai]
        BA --> B8[Bucket 8: null]
        BA --> B9[Bucket 9: null]
        BA --> B10[Bucket 10: Node key: Charlie, value: Pune]
        BA --> B11[Bucket 11: null]
        BA --> B12[Bucket 12: null]
        BA --> B13[Bucket 13: null]
        BA --> B14[Bucket 14: null]
        BA --> B15[Bucket 15: null]
    end
```

---

## 🧠 Key Insight

- **Collision** occurs when two keys hash to the same bucket index.
- HashMap resolves this by chaining nodes in a linked list (or tree if chain length > 8 in Java 8+).
- Retrieval (`get`) will traverse the chain until the matching key is found.

---

👉 Next step: do you want me to show **how retrieval (`get`) works in this collision case** — i.e., how HashMap traverses the linked list in bucket 2 to find the correct value?

Great, Nav — let’s walk through **retrieval (`get`) in a collision case** step by step, and then visualize it with diagrams that Obsidian can parse correctly.

---

## ⚙️ Scenario

We already have:

```java
map.put("Nav", "Odisha");   // bucket 2
map.put("Eve", "Kolkata");  // also bucket 2 (collision)
```

Now we call:

```java
map.get("Eve");
```

---

## 🔎 Steps in Retrieval

1. Compute `hashCode("Eve")` → spread → bucket index = 2.
2. Go to **bucket 2**.
3. Traverse the chain:
    - First node: key = `"Nav"` → not equal.
    - Next node: key = `"Eve"` → match found.
4. Return value = `"Kolkata"`.

---

## 📊 Sequence Diagram: Retrieval in Collision Case

```mermaid
sequenceDiagram
    participant Client
    participant HashMap
    participant BucketArray
    participant Node1 as Node("Nav","Odisha")
    participant Node2 as Node("Eve","Kolkata")

    Client->>HashMap: get("Eve")
    HashMap->>HashMap: compute hashCode("Eve")
    HashMap->>BucketArray: index = 2
    BucketArray->>Node1: check key "Nav"
    Node1-->>HashMap: not equal
    BucketArray->>Node2: check key "Eve"
    Node2-->>HashMap: match found, return "Kolkata"
    HashMap-->>Client: value = "Kolkata"
```

---

## 🧠 Memory Model Diagram (Collision Chain in Bucket 2)

```mermaid
graph TD
    subgraph Heap
        BA[Bucket Array size: 16]
        BA --> B2[Bucket 2: Node key: Nav, value: Odisha]
        B2 --> N2[Next Node key: Eve, value: Kolkata]
        BA --> B5[Bucket 5: Node key: Alice, value: Delhi]
        BA --> B7[Bucket 7: Node key: Bob, value: Mumbai]
        BA --> B10[Bucket 10: Node key: Charlie, value: Pune]
    end
```

---

## 🧩 Key Insight

- Retrieval in a collision case means **traversing the chain** until the correct key is found.
- In Java 8+, if the chain grows too long (>8), it becomes a **red–black tree** for faster lookup.
- But the principle is the same: start at the bucket, walk through nodes until key matches.

---

👉 Next step: do you want me to show **what happens when the load factor threshold is exceeded** (resize → bucket array doubles → all entries rehashed)? That’s the next big internal behavior of HashMap.

Perfect, Nav — now let’s look at what happens when the **load factor threshold is exceeded** in a `HashMap`. This is one of the most important internal behaviors.

---

## ⚙️ Scenario

- Initial capacity = **16 buckets**.
- Load factor = **0.75** → resize when 12 buckets are filled.
- Suppose we keep adding entries until the 13th insertion.

At this point:

1. HashMap detects that `size > capacity × loadFactor`.  
    → `13 > 16 × 0.75 = 12`.
2. It **resizes** the bucket array:
    - New capacity = **32 buckets** (double).
    - All existing entries are **rehashed** into the new array.

---

## 🔎 Step-by-Step Resize Process

1. Create a new bucket array of size 32.
2. For each existing entry:
    - Recompute bucket index using new capacity.
    - Place node in new bucket.
    - If collisions exist, rebuild chains (linked list or tree).
3. Update internal references so the HashMap now points to the new array.

---

## 📊 Sequence Diagram: Resize Trigger

```mermaid
sequenceDiagram
    participant Client
    participant HashMap
    participant OldArray as BucketArray(16)
    participant NewArray as BucketArray(32)

    Client->>HashMap: put(13th entry)
    HashMap->>HashMap: check size vs loadFactor
    HashMap-->>HashMap: threshold exceeded
    HashMap->>NewArray: create new bucket array (32)
    loop rehash all entries
        OldArray->>HashMap: provide entry
        HashMap->>NewArray: recompute index, insert node
    end
    HashMap-->>Client: insertion complete (resized)
```

---

## 🧠 Memory Model Diagram (Before vs After Resize)

### Before Resize (capacity = 16)

```mermaid
graph TD
    subgraph Heap
        BA16[Bucket Array size: 16]
        BA16 --> B2[Bucket 2: Node key: Nav, value: Odisha]
        BA16 --> B5[Bucket 5: Node key: Alice, value: Delhi]
        BA16 --> B7[Bucket 7: Node key: Bob, value: Mumbai]
        BA16 --> B10[Bucket 10: Node key: Charlie, value: Pune]
        BA16 --> B2c[Bucket 2 chain: Node key: Eve, value: Kolkata]
    end
```

### After Resize (capacity = 32)

```mermaid
graph TD
    subgraph Heap
        BA32[Bucket Array size: 32]
        BA32 --> NB2[Bucket 2: Node key: Nav, value: Odisha]
        BA32 --> NB5[Bucket 5: Node key: Alice, value: Delhi]
        BA32 --> NB7[Bucket 7: Node key: Bob, value: Mumbai]
        BA32 --> NB10[Bucket 10: Node key: Charlie, value: Pune]
        BA32 --> NB18[Bucket 18: Node key: Eve, value: Kolkata]
    end
```

---

## 🧩 Key Insight

- **Resizing doubles capacity** and redistributes entries.
- Keys may move to **different buckets** because index calculation depends on capacity.
- This ensures performance stays close to **O(1)** even as the map grows.

---

👉 Next step: do you want me to show **how retrieval works after resize** — i.e., how the same key might now be found in a different bucket index due to rehashing?

Excellent, Nav — let’s visualize **before vs after resize** so you can see clearly which entries stay in the same bucket and which move.

---

## ⚙️ Scenario Recap

- Capacity doubles: **16 → 32**.
- Index calculation: `index = hash & (capacity - 1)`.
- After resize, the new mask (`31` instead of `15`) adds one more bit.
- If that bit = 0 → entry stays in same bucket.
- If that bit = 1 → entry moves to **oldIndex + oldCapacity**.

---

## 📊 Memory Model Diagram — Before Resize (capacity = 16)

```mermaid
graph TD
    subgraph Heap
        BA16[Bucket Array size: 16]
        BA16 --> B2[Bucket 2: Nav → Odisha]
        BA16 --> B2c[Bucket 2 chain: Eve → Kolkata]
        BA16 --> B5[Bucket 5: Alice → Delhi]
        BA16 --> B7[Bucket 7: Bob → Mumbai]
        BA16 --> B10[Bucket 10: Charlie → Pune]
    end
```

---

## 📊 Memory Model Diagram — After Resize (capacity = 32)

```mermaid
graph TD
    subgraph Heap
        BA32[Bucket Array size: 32]
        BA32 --> NB2[Bucket 2: Nav → Odisha] 
        BA32 --> NB18[Bucket 18: Eve → Kolkata] 
        BA32 --> NB5[Bucket 5: Alice → Delhi]
        BA32 --> NB7[Bucket 7: Bob → Mumbai]
        BA32 --> NB10[Bucket 10: Charlie → Pune]
    end

```

---

## 🧠 Key Insight

- `"Nav"` stayed in **bucket 2** (extra bit = 0).
- `"Eve"` moved to **bucket 18** (extra bit = 1).
- `"Alice"`, `"Bob"`, `"Charlie"` stayed in their original buckets.
- This redistribution keeps lookup performance efficient after resize.

---

👉 Do you want me to now show a **sequence diagram of retrieval after resize** (e.g., how `get("Eve")` now directly goes to bucket 18 instead of traversing a chain in bucket 2)? That would complete the resize story.

Perfect, Nav — now let’s show what happens when **bucket 2 grows beyond 8 entries**. In Java 8+, HashMap converts the linked list into a **red–black tree** to keep lookups efficient (O(log n) instead of O(n)).

---

## ⚙️ Scenario

- Bucket 2 initially had a chain:  
    `Nav → Odisha`, `Eve → Kolkata`, plus more entries.
- Once the chain length exceeds **8 nodes**, HashMap **treeifies** the bucket.
- That means instead of a linked list, bucket 2 now stores a **balanced binary tree** of nodes.

---

## ✅ Memory Model Diagram — Bucket 2 Treeified

```mermaid
graph TD
    subgraph Heap
        B2[Bucket 2: Tree Root]
        B2 --> N1[Node key: Nav, value: Odisha]
        B2 --> N2[Node key: Eve, value: Kolkata]
        B2 --> N3[Node key: Alice, value: Delhi]
        B2 --> N4[Node key: Bob, value: Mumbai]
        B2 --> N5[Node key: Charlie, value: Pune]
        B2 --> N6[Node key: David, value: Ranchi]
        B2 --> N7[Node key: Frank, value: Cuttack]
        B2 --> N8[Node key: Grace, value: Bhubaneswar]
        B2 --> N9[Node key: Henry, value: Puri]
    end
```

---

## 🧠 Key Insight

- **Before treeification:** bucket 2 stored nodes in a linked list.
- **After treeification:** bucket 2 stores nodes in a **red–black tree**.
- This ensures faster lookups when many collisions occur.
- Retrieval now uses **binary search on the tree** instead of linear traversal.

---

👉 Do you want me to also show a **sequence diagram of retrieval in a treeified bucket** — so you can see how `get("Grace")` navigates left/right in the tree instead of walking a chain?


Perfect, Nav — let’s show **side‑by‑side how bucket 2 looks when storing entries in a linked list vs when it gets treeified** after more than 8 nodes.

---

## 📊 Memory Model — Bucket 2 as Linked List

```mermaid
graph TD
    subgraph Heap
        B2[Bucket 2: Head Node]
        B2 --> N1[Node key: Nav, value: Odisha]
        N1 --> N2[Node key: Eve, value: Kolkata]
        N2 --> N3[Node key: Alice, value: Delhi]
        N3 --> N4[Node key: Bob, value: Mumbai]
        N4 --> N5[Node key: Charlie, value: Pune]
        N5 --> N6[Node key: David, value: Ranchi]
        N6 --> N7[Node key: Frank, value: Cuttack]
        N7 --> N8[Node key: Grace, value: Bhubaneswar]
        N8 --> N9[Node key: Henry, value: Puri]
    end
```

- Here, bucket 2 stores nodes in a **linked list chain**.
- Retrieval means traversing one node at a time until the key matches.
- Time complexity → O(n) in worst case.

---

## 📊 Memory Model — Bucket 2 Treeified (Red–Black Tree)

```mermaid
graph TD
    B2[Bucket 2: Tree Root]
    B2 --> L1[Left Child: Nav → Odisha]
    B2 --> R1[Right Child: Eve → Kolkata]

    L1 --> LL1[Alice → Delhi]
    L1 --> LR1[Bob → Mumbai]

    R1 --> RL1[Charlie → Pune]
    R1 --> RR1[Grace → Bhubaneswar]

```

- Once the chain length exceeds **8 nodes**, HashMap converts the linked list into a **balanced red–black tree**.
- Retrieval now uses **binary search on the tree**.
- Time complexity → O(log n), much faster than linear traversal.

---

## 🧠 Key Insight

- **Linked list bucket:** one straight chain, O(n) lookup.
    
- **Treeified bucket:** balanced binary tree, O(log n) lookup.
    
- Nodes are distributed across **left and right branches** based on hash ordering.
    
- This ensures efficient retrieval even when many collisions occur.

---

👉 Do you want me to now show a **sequence diagram of retrieval in the treeified bucket** (e.g., how `get("Grace")` navigates left/right in the tree instead of walking node by node)?

Great question, Nav — let’s break down **O(n)** and **O(log n)** in the context of HashMap buckets so it’s crystal clear.

---

## ⏱️ Big‑O Notation Basics

Big‑O notation describes how the **time complexity** of an operation grows as the number of elements increases.

- **O(n)** → Linear time
    
    - Means the time taken grows directly with the number of elements `n`.
    - Example: If you have 10 nodes in a linked list, worst‑case lookup might take 10 steps.
    - If you have 1,000 nodes, worst‑case lookup might take 1,000 steps.
    - **Linked list bucket** behaves like this.
- **O(log n)** → Logarithmic time
    
    - Means the time taken grows much slower than the number of elements.
    - Example: If you have 1,000 nodes in a balanced tree, lookup might take only about 10 steps (because log₂(1000) ≈ 10).
    - If you have 1,000,000 nodes, lookup might take ~20 steps.
    - **Treeified bucket (red–black tree)** behaves like this.

---

## 📊 Visual Comparison

### Linked List (O(n))

```mermaid
graph TD
    B2[Bucket 2: Head Node]
    B2 --> N1[Nav]
    N1 --> N2[Eve]
    N2 --> N3[Alice]
    N3 --> N4[Bob]
    N4 --> N5[Charlie]
    N5 --> N6[David]
    N6 --> N7[Frank]
    N7 --> N8[Grace]
    N8 --> N9[Henry]
```

- Retrieval: walk node by node.
- Worst case = check all `n` nodes.

---

### Treeified Bucket (O(log n))

```mermaid
graph TD
    Root[Bucket 2: Tree Root]
    Root --> L[Left Subtree]
    Root --> R[Right Subtree]

    L --> L1[Nav]
    L --> L2[Eve]

    R --> R1[Alice]
    R --> R2[Bob]
    R --> R3[Charlie]
    R --> R4[Grace]
```

- Retrieval: navigate left/right based on hash ordering.
- Worst case = about `log₂(n)` steps.

---

## 🧠 Key Insight

- **Linked list:** simple but slow when many collisions → O(n).
- **Treeified bucket:** balanced binary tree → O(log n).
- That’s why Java 8 introduced treeification: to keep HashMap performant even when collisions pile up.

---

👉 Do you want me to now show a **sequence diagram of retrieval in the treeified bucket** (e.g., how `get("Grace")` navigates left/right until it finds the node)? That will make the O(log n) behavior very concrete.

```mermaid
graph TD
    StackVar[Stack: map variable] --> HM[HashMap object on Heap]
    HM --> BA[Bucket Array]
    BA --> B2[Bucket 2]
    B2 --> N1[Node Nav → Odisha]
    B2 --> N2[Node Eve → Kolkata]


```