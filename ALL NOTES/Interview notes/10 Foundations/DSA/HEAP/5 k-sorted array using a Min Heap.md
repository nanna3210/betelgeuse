---
notion_page_id: 3f5db6aa-17a8-81e6-93a9-f2f1e8f3274b
---
```java
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int                       num[] = { 42, 10, 60, 5, 33, 90, 25};  
       int                       k     = 3;  
       int idx = 0;  
    PriorityQueue < Integer > pq = new PriorityQueue <> ();  
    for(int i :num) {  
       pq.add ( i );  
       if ( pq.size () > k ) {  
          num[ idx++ ] = pq.poll ();  
       }  
    }  
    while ( pq.size ()>0 ){  
       num[ idx++ ] = pq.poll ();  
    }       System.out.println (Arrays.toString ( num ));  
  
       }  
    }
```

This code is implementing a **partial sorting algorithm using a Min Heap**.  
More specifically, it is doing a **Heap-based sorting where the array is assumed to be _k-sorted_**.

This technique is commonly called:

> **Sorting a K-Sorted Array using a Heap**

---

# 1️⃣ What is a K-Sorted Array?

An array is **k-sorted (or nearly sorted)** if every element is **at most k positions away from its correct sorted position**.

Example:

```
Original sorted array
[5, 10, 25, 33, 42, 60, 90]
```

A **k = 3 sorted version** could look like:

```
[42, 10, 60, 5, 33, 90, 25]
```

Each element is not too far from its sorted place.

---

# 2️⃣ What the Code Does

Your code **sorts the array using a heap of size k+1**.

Idea:

```
Take first k+1 elements
Find smallest
Place it in correct position
Slide window forward
```

---

# 3️⃣ Algorithm Flow

```mermaid
flowchart TD
A[Start reading array]
B[Insert element into Min Heap]
C{Heap size > k ?}
D[Remove smallest]
E[Place into array]
F[Continue]

A --> B
B --> C
C -->|Yes| D
D --> E
E --> F
C -->|No| F
```

---

# 4️⃣ Given Input

```
num = [42, 10, 60, 5, 33, 90, 25]
k = 3
```

Min Heap:

```
PriorityQueue<Integer>
```

---

# 5️⃣ Step-by-Step Dry Run

### Start

```
idx = 0
heap = []
```

---

## Step 1 — Insert 42

```
heap = [42]
```

---

## Step 2 — Insert 10

```
heap = [10,42]
```

Tree

```mermaid
graph TD
A[10]
A --> B[42]
```

---

## Step 3 — Insert 60

```
heap = [10,42,60]
```

---

## Step 4 — Insert 5

```
heap = [5,10,60,42]
```

Now:

```
size > k
```

Remove smallest

```
poll() → 5
```

Place into array:

```
num[0] = 5
```

```
idx = 1
```

Heap now

```
[10,42,60]
```

---

## Step 5 — Insert 33

```
heap = [10,33,60,42]
```

Remove smallest

```
poll() → 10
```

```
num[1] = 10
```

Heap

```
[33,42,60]
```

---

## Step 6 — Insert 90

```
heap = [33,42,60,90]
```

Remove smallest

```
poll() → 33
```

```
num[2] = 33
```

Heap

```
[42,90,60]
```

---

## Step 7 — Insert 25

```
heap = [25,42,60,90]
```

Remove smallest

```
poll() → 25
```

```
num[3] = 25
```

Heap

```
[42,90,60]
```

---

# 6️⃣ Final Drain Phase

Now empty remaining heap.

```
poll() → 42
poll() → 60
poll() → 90
```

Array becomes:

```
[5,10,33,25,42,60,90]
```

---

# 7️⃣ Final Output

```
[5, 10, 33, 25, 42, 60, 90]
```

⚠️ Notice:

```
33 and 25 are swapped
```

This means the input **was not perfectly k-sorted**, so the algorithm cannot fully sort it.

---

# 8️⃣ Why This Algorithm Works

When an array is **k-sorted**, the smallest element must be within **k+1 positions**.

Example:

```
Window size = k + 1
```

Visualization

```mermaid
graph LR
A[42] --> B[10] --> C[60] --> D[5]
```

Smallest must exist inside this window.

Heap finds it quickly.

---

# 9️⃣ Time Complexity

|Method|Complexity|
|---|---|
|Normal Sorting|O(n log n)|
|K-Sorted Heap|**O(n log k)**|

If

```
k << n
```

This is **much faster**.

---

# 🔟 Real-World Uses

### Streaming systems

Example:

```
log entries arriving slightly out of order
```

---

### Network packet ordering

Packets may arrive slightly shuffled.

---

### Scheduling systems

Tasks arrive nearly sorted by time.

---

# 🧠 Interview Ready Answer

> This code sorts a **k-sorted array using a Min Heap**.  
> The algorithm maintains a heap of size **k+1**, ensuring that the smallest element among the next k elements is always extracted and placed in the correct position.  
> This allows sorting in **O(n log k)** time instead of **O(n log n)**.

---

# ❓ Common Interview Question

**Why heap size is k+1 and not k?**

Because the correct element could be **k positions ahead**, so we must check **k+1 elements**.

---

✅ If you'd like, I can also show you **a visual animation of this algorithm sliding the heap window across the array**, which makes the concept extremely clear.