---
notion_page_id: 3f5db6aa-17a8-818d-ba93-ebf4957d6619
---
Great 👍 Let’s understand the **Top-K Heap Philosophy**.  
Once you understand this **mental model**, you can solve many interview problems like:

- Kth Largest Element
    
- Kth Smallest Element
    
- Top K Frequent Elements
    
- Median of Stream
    
- Merge K Sorted Lists
    

---

# 1️⃣ The Core Philosophy

When solving **Top K problems**, remember one rule:

> **We never store all elements — we store only K important elements.**

Why?

Because storing all elements usually leads to:

```
Sorting → O(n log n)
```

But heap allows:

```
O(n log k)
```

Which is much faster when **k << n**.

---

# 2️⃣ The Thinking Process (Interview Strategy)

Whenever you see:

```
Top K
Kth Largest
Kth Smallest
```

Ask yourself:

```
What elements should I keep in the heap?
```

Then follow this rule:

|Problem|Heap Type|
|---|---|
|Kth Largest|Min Heap|
|Kth Smallest|Max Heap|

---

# 3️⃣ Why This Works

## Kth Largest Example

Find **3rd largest element**

Numbers:

```
13 24 56 67 89 34 77 55
```

Sorted:

```
13 24 34 55 56 67 77 89
```

Largest elements:

```
89
77
67  ← answer
```

Instead of storing all numbers, we **store only 3 largest numbers**.

---

# 4️⃣ Visualization

### Step-by-Step Heap Growth

```mermaid
flowchart TD

A[Insert 13] --> B[Heap: 13]

B --> C[Insert 24]
C --> D[Heap: 13,24]

D --> E[Insert 56]
E --> F[Heap: 13,24,56]

F --> G[Insert 67]
G --> H[Remove smallest]

H --> I[Heap: 24,56,67]
```

We keep only **3 largest numbers**.

---

# 5️⃣ Final Heap

After processing all numbers:

```
[67,77,89]
```

Min Heap structure:

```mermaid
graph TD
A[67]
A --> B[89]
A --> C[77]
```

Root = **67**

Which is the **3rd largest element**.

---

# 6️⃣ Generic Template (Very Important)

### Kth Largest

```java
PriorityQueue<Integer> heap = new PriorityQueue<>();

for(int n : nums){

    heap.add(n);

    if(heap.size() > k){
        heap.poll();
    }
}

return heap.peek();
```

Explanation:

|Step|Purpose|
|---|---|
|Insert element|Consider candidate|
|Size > k|Remove smallest|
|Heap stores|K largest elements|

---

# 7️⃣ Kth Smallest Template

```java
PriorityQueue<Integer> heap =
        new PriorityQueue<>(Collections.reverseOrder());

for(int n : nums){

    heap.add(n);

    if(heap.size() > k){
        heap.poll();
    }
}

return heap.peek();
```

Here we remove **largest element**, keeping the **k smallest elements**.

---

# 8️⃣ Mental Model

Think of a **VIP room with capacity K**.

Example:

```
K = 3
```

Rule:

```
Room can only contain 3 people.
```

When a new person enters:

```
If room > 3 → kick out the least important person.
```

Visualization:

```mermaid
flowchart TD

A[New Element Arrives]

A --> B[Insert into Heap]

B --> C{Heap size > K?}

C -->|Yes| D[Remove least important]

C -->|No| E[Keep]
```

---

# 9️⃣ Real World Use Cases

### Google Search

Top K results for query.

```
Millions of pages
Only show top 10
```

Heap keeps **top 10 ranked pages**.

---

### Banking Fraud Detection

Find **top 100 suspicious transactions**.

---

### Streaming Data

Example:

```
Find top 10 trending hashtags
```

Heap maintains **top 10 frequencies**.

---

# 🔟 Time Complexity

|Operation|Cost|
|---|---|
|Insert|O(log k)|
|Remove|O(log k)|
|Total|**O(n log k)**|

Better than sorting:

```
O(n log n)
```

---

# 🧠 Interview Ready Answer

> Top-K problems are efficiently solved using a heap of size **K**.  
> While iterating through elements, we insert each element into the heap.  
> If the heap size exceeds **K**, we remove the root element.  
> This ensures the heap always contains the **K most relevant elements**, and the root represents the **Kth element**.

---

# ❓ Common & Tricky Interview Questions

### 1️⃣ Why use Min Heap for Kth Largest?

Because we want the **smallest among the K largest numbers** at the root.

---

### 2️⃣ Why keep heap size K?

To avoid storing unnecessary elements.

---

### 3️⃣ Why complexity is `O(n log k)`?

Each insertion and removal costs:

```
log k
```

And we process `n` elements.

---

### 4️⃣ When should we use Max Heap?

When finding **Kth smallest element**.

---

### 5️⃣ Why not sort?

Sorting is slower when:

```
k << n
```

---

# ⭐ Pro Interview Insight

Almost **80% heap interview problems follow the same pattern**:

```
1. Maintain heap size = K
2. Insert element
3. If size > K → remove root
4. Return heap.peek()
```

Once you understand this **pattern**, many problems become trivial.

---

✅ If you'd like, I can also show you the **5 most important Heap interview problems (Amazon / Google favorites)** with diagrams and intuition.