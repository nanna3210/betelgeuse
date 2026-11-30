---
notion_page_id: 3f5db6aa-17a8-81c6-912f-dd8019e2c377
---
Let's take a **clear unsorted array example** and understand the **Top-K Heap philosophy step-by-step with diagrams and dry run**.

We will solve the problem:

> **Find the 3rd Largest Element in an Unsorted Array**

---

# 1️⃣ Problem

Unsorted array:

```
[42, 10, 60, 5, 33, 90, 25]
```

```
k = 3
```

Goal:

```
Find 3rd largest element
```

---

# 2️⃣ Sorted View (Just to know the answer)

If we sort:

```
[5, 10, 25, 33, 42, 60, 90]
```

Largest numbers:

```
90
60
42   ← 3rd largest
```

So answer should be:

```
42
```

But **we will NOT sort**.  
We will use **Heap with O(n log k)**.

---

# 3️⃣ Algorithm

Use **Min Heap of size K**.

Why?

Because the root will always store the **smallest of the K largest elements**.

```java
PriorityQueue<Integer> heap = new PriorityQueue<>();
```

---

# 4️⃣ Algorithm Flow

```mermaid
flowchart TD

A[Read element from array]
B[Insert into Min Heap]
C{Heap size > k ?}
D[Remove smallest element]
E[Continue scanning]

A --> B
B --> C
C -->|Yes| D
C -->|No| E
D --> E
```

---

# 5️⃣ Dry Run (Step by Step)

Array:

```
[42, 10, 60, 5, 33, 90, 25]
```

```
k = 3
```

---

## Step 1 — Insert 42

Heap:

```
[42]
```

Tree:

```mermaid
graph TD
A[42]
```

---

## Step 2 — Insert 10

Heap becomes:

```
[10, 42]
```

Min heap automatically places **smallest at root**.

```mermaid
graph TD
A[10]
A --> B[42]
```

---

## Step 3 — Insert 60

Heap:

```
[10, 42, 60]
```

Tree:

```mermaid
graph TD
A[10]
A --> B[42]
A --> C[60]
```

Heap size = **3 (OK)**

---

## Step 4 — Insert 5

Heap temporarily:

```
[5, 10, 60, 42]
```

Tree:

```mermaid
graph TD
A[5]
A --> B[10]
A --> C[60]
B --> D[42]
```

Now:

```
size = 4 > k
```

Remove smallest:

```
remove 5
```

Heap becomes:

```
[10, 42, 60]
```

Meaning:

```
5 is too small to be in Top 3
```

---

## Step 5 — Insert 33

Heap temporarily:

```
[10, 33, 60, 42]
```

Tree:

```mermaid
graph TD
A[10]
A --> B[33]
A --> C[60]
B --> D[42]
```

Remove smallest:

```
remove 10
```

Heap becomes:

```
[33, 42, 60]
```

Now we keep **3 largest so far**.

---

## Step 6 — Insert 90

Heap temporarily:

```
[33, 42, 60, 90]
```

Remove smallest:

```
remove 33
```

Heap becomes:

```
[42, 90, 60]
```

Tree:

```mermaid
graph TD
A[42]
A --> B[90]
A --> C[60]
```

---

## Step 7 — Insert 25

Heap temporarily:

```
[25, 42, 60, 90]
```

Remove smallest:

```
remove 25
```

Heap remains:

```
[42, 90, 60]
```

---

# 6️⃣ Final Heap

```
[42, 90, 60]
```

Tree:

```mermaid
graph TD
A[42]
A --> B[90]
A --> C[60]
```

Root = **42**

---

# 7️⃣ Result

```
heap.peek() = 42
```

Which is:

```
3rd Largest Element
```

---

# 8️⃣ Why This Works

The heap **always keeps only K largest elements**.

Visualization:

|Step|Heap Content|
|---|---|
|42|[42]|
|10|[10,42]|
|60|[10,42,60]|
|5|remove 5|
|33|remove 10|
|90|remove 33|
|25|remove 25|

Final heap:

```
[42,60,90]
```

Smallest among them = **42**.

---

# 9️⃣ Code Implementation

```java
import java.util.PriorityQueue;

public class TopKExample {

    public static void main(String[] args) {

        int[] arr = {42,10,60,5,33,90,25};
        int k = 3;

        PriorityQueue<Integer> heap = new PriorityQueue<>();

        for(int n : arr){

            heap.add(n);

            if(heap.size() > k){
                heap.poll();
            }
        }

        System.out.println(heap.peek());
    }
}
```

Output:

```
42
```

---

# 🔟 Time Complexity

|Method|Complexity|
|---|---|
|Sorting|O(n log n)|
|Heap|**O(n log k)**|

For large data:

```
n = 1,000,000
k = 10
```

Heap is **much faster**.

---

# 🧠 Mental Model (Important)

Think of a **VIP room with capacity K**.

```
Room size = 3
```

Rules:

```
Anyone can enter
But if room > 3
Kick out the smallest person
```

Finally the room contains:

```
3 largest people
```

---

✅ If you'd like, I can also show you **the most powerful heap visualization that explains Top-K, Kth Largest, Kth Smallest, Median Stream in one diagram** (this is how senior engineers think about heaps).