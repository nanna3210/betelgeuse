---
notion_page_id: 3f5db6aa-17a8-8163-b821-d8dd29ff84aa
---
## Heap Data Structure (Java / Computer Science) 🌳

**Heap** is a **special type of binary tree used to efficiently get the minimum or maximum element**.

It is widely used in:

- **Priority Queue**
    
- **Heap Sort**
    
- **Scheduling systems**
    
- **Dijkstra's Algorithm**
    
- **Top-K problems**
    

---

# 1️⃣ What is a Heap?

A **Heap** is a **Complete Binary Tree** that follows a **Heap Property**.

### Heap Property

There are two types:

|Type|Rule|
|---|---|
|**Max Heap**|Parent ≥ Children|
|**Min Heap**|Parent ≤ Children|

---

# 2️⃣ Structure of Heap

### Max Heap Example

```mermaid
graph TD
A[50]
A --> B[30]
A --> C[40]
B --> D[10]
B --> E[20]
C --> F[35]
C --> G[25]
```

Rule:

```
50 > 30,40
30 > 10,20
40 > 35,25
```

Largest element is always at **root**.

---

### Min Heap Example

```mermaid
graph TD
A[10]
A --> B[20]
A --> C[15]
B --> D[30]
B --> E[40]
C --> F[50]
C --> G[60]
```

Rule:

```
10 < 20,15
20 < 30,40
15 < 50,60
```

Smallest element is always at **root**.

---

# 3️⃣ Important Property — Complete Binary Tree

Heap must always be a **Complete Binary Tree**.

Meaning:

- Every level filled **left → right**
    
- Last level may be partially filled **but only from left**
    

Example:

```mermaid
graph TD
A[10]
A --> B[20]
A --> C[30]
B --> D[40]
B --> E[50]
C --> F[60]
```

Valid heap structure.

But this is **not valid**:

```
      10
     /  \
   20   30
     \
     50
```

Because left child missing.

---

# 4️⃣ Array Representation (Most Important Concept)

Heap is usually stored in an **array**, not pointers.

Example heap:

```
        10
      /    \
    20      15
   /  \    /
 30   40  50
```

Array representation:

```
[10, 20, 15, 30, 40, 50]
```

Index relationships:

|Node|Formula|
|---|---|
|Parent|(i-1)/2|
|Left Child|2i + 1|
|Right Child|2i + 2|

---

### Visualization

```mermaid
graph TD
A[0:10]
A --> B[1:20]
A --> C[2:15]
B --> D[3:30]
B --> E[4:40]
C --> F[5:50]
```

---

# 5️⃣ Core Operations of Heap

|Operation|Time Complexity|
|---|---|
|Insert|O(log n)|
|Delete Root|O(log n)|
|Peek|O(1)|
|Build Heap|O(n)|

---

# 6️⃣ Insert Operation (Heapify Up)

Example inserting **5 into Min Heap**

Before:

```
        10
      /    \
    20      15
   /  \    /
 30   40  50
```

Step 1 — Insert at last

```
        10
      /    \
    20      15
   /  \    / \
 30   40  50  5
```

Step 2 — Heapify Up

```
        5
      /    \
    20      10
   /  \    / \
 30   40  50  15
```

Process:

```mermaid
flowchart TD
A[Insert at last position]
B[Compare with parent]
C[Swap if needed]
D[Repeat until heap property satisfied]

A --> B --> C --> D
```

---

# 7️⃣ Delete Operation (Heapify Down)

Delete root.

Example Min Heap

Before:

```
        5
      /    \
    20      10
   /  \    / \
 30   40  50  15
```

Step 1 — Move last element to root

```
        15
      /    \
    20      10
   /  \    /
 30   40  50
```

Step 2 — Heapify Down

```
        10
      /    \
    20      15
   /  \    /
 30   40  50
```

---

# 8️⃣ Java Implementation

Java provides built-in **PriorityQueue** which is a **Min Heap**.

```java
import java.util.PriorityQueue;

public class HeapExample {
    public static void main(String[] args) {

        PriorityQueue<Integer> heap = new PriorityQueue<>();

        heap.add(10);
        heap.add(5);
        heap.add(30);
        heap.add(2);

        System.out.println(heap.peek()); // smallest element

        while(!heap.isEmpty()) {
            System.out.println(heap.poll());
        }
    }
}
```

Output:

```
2
5
10
30
```

---

# 9️⃣ Real World Use Cases

### 1️⃣ Priority Scheduling

CPU scheduler picks **highest priority process first**.

Heap helps quickly retrieve it.

---

### 2️⃣ Top K Largest Elements

Example:

```
Find top 3 largest numbers from 1 million numbers
```

Use **Min Heap of size K**.

---

### 3️⃣ Dijkstra Shortest Path

Used in:

- Google Maps
    
- Network routing
    

---

# 🔟 Heap vs Binary Search Tree

|Feature|Heap|BST|
|---|---|---|
|Structure|Complete Tree|Any structure|
|Search|O(n)|O(log n)|
|Min/Max|O(1)|O(log n)|
|Usage|Priority Queue|Searching|

---

# 🎯 Interview Ready Definition

**Heap is a complete binary tree that satisfies the heap property where the parent node is either greater than or smaller than its children. It is commonly implemented using arrays and is used to efficiently access the minimum or maximum element.**

---

# ❓ Common & Tricky Interview Questions

### 1️⃣ Why heap is complete binary tree?

Because it allows **efficient array representation without wasting space**.

---

### 2️⃣ Why is heap stored in array?

Because parent/child index can be calculated directly.

---

### 3️⃣ Why heap insertion is O(log n)?

Because element may travel **height of tree**.

Height of heap = **log n**

---

### 4️⃣ What is heapify?

Process of restoring heap property.

Two types:

- **Heapify Up**
    
- **Heapify Down**
    

---

### 5️⃣ Why is heap useful for Top K problems?

Because we don't need to sort entire data.

Heap keeps **only K important elements**.

---

💡 If you want, I can also show you **the philosophy of heap (how to think when solving heap problems like Top K, Kth largest, Median of stream, etc.)** which is **very important for interviews and competitive coding.**