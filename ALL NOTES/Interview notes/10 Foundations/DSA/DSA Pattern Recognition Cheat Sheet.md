---
notion_page_id: 3f5db6aa-17a8-81b6-a670-cdb6d81fc189
---
Excellent. 🔥  
This is what separates **random solvers** from **pattern masters**.

Below is your **DSA Pattern Recognition Cheat Sheet** — designed so that:

- You can classify problems in under 60 seconds
    
- You stop guessing
    
- You start seeing structure
    

Save this. Revise weekly.

---

# 🧠 DSA PATTERN RECOGNITION CHEAT SHEET

---

# 🟢 1️⃣ ARRAY / HASHING PATTERN

## 🔍 Trigger Words

- Pair sum
    
- Two numbers
    
- Duplicates
    
- Frequency
    
- Count occurrences
    
- Longest consecutive
    
- Subarray sum
    

## 🧠 Ask Yourself

- Can I store something while scanning?
    
- Can I use HashMap or HashSet?
    
- Is complement involved?
    

## ⚡ Core Tools

- HashMap
    
- HashSet
    
- Prefix sum
    
- Running max/min
    

## ⏱ Complexity Target

O(n)

---

# 🟢 2️⃣ TWO POINTERS PATTERN

## 🔍 Trigger Words

- Sorted array
    
- Remove duplicates
    
- Palindrome
    
- Pair with condition
    
- Reverse
    

## 🧠 Mental Model

```
L → ← R
```

Move pointers based on condition.

## ⚡ Variations

- Same direction (fast/slow)
    
- Opposite direction
    

---

# 🟢 3️⃣ SLIDING WINDOW

## 🔍 Trigger Words

- Subarray
    
- Substring
    
- Longest
    
- Shortest
    
- At most K
    
- Exactly K
    

## 🧠 Mental Model

```
[L .... R]
Expand R
Shrink L when invalid
```

## ⚡ Common Structures

- HashMap for frequency
    
- Count variable
    
- Window size tracking
    

---

# 🟢 4️⃣ BINARY SEARCH (ON VALUE SPACE)

## 🔍 Trigger Words

- Minimum possible
    
- Maximum feasible
    
- Capacity
    
- First true
    
- Search in rotated
    
- Peak element
    

## 🧠 Check This

Is the answer space monotonic?

Example:

```
False False False True True True
```

Binary search finds boundary.

---

# 🟢 5️⃣ LINKED LIST POINTER PATTERN

## 🔍 Trigger Words

- Cycle detection
    
- Middle node
    
- Reverse
    
- Merge
    

## 🧠 Classic Tricks

- Slow & Fast pointer
    
- Dummy node
    
- prev → curr → next
    

---

# 🟢 6️⃣ STACK (MONOTONIC STACK)

## 🔍 Trigger Words

- Next greater
    
- Previous smaller
    
- Histogram
    
- Temperature
    
- Span
    

## 🧠 Rule

If problem needs nearest greater/smaller → stack.

Maintain increasing or decreasing order.

---

# 🟢 7️⃣ HEAP / PRIORITY QUEUE

## 🔍 Trigger Words

- Top K
    
- K largest
    
- K smallest
    
- Stream
    
- Median
    

## 🧠 Rule

Maintain only K elements.

Time:  
O(n log k)

---

# 🟢 8️⃣ TREE / DFS / BFS

## 🔍 Trigger Words

- Path
    
- Depth
    
- Height
    
- Ancestor
    
- Traverse
    
- Level order
    

## 🧠 Think

Divide & conquer:  
What do children return?

DFS Template:

```java
if (node == null) return base;
left = dfs(node.left);
right = dfs(node.right);
```

---

# 🟢 9️⃣ BACKTRACKING

## 🔍 Trigger Words

- All combinations
    
- All permutations
    
- Generate
    
- Subsets
    
- N-Queens
    
- Word search
    

## 🧠 Template

```
Choose
Explore
Undo
```

Tree of decisions.

---

# 🟢 🔟 DYNAMIC PROGRAMMING

## 🔍 Trigger Words

- Max profit
    
- Min cost
    
- Count ways
    
- Longest subsequence
    
- Partition
    
- Optimization
    

## 🧠 Ask

Is recursion repeating same subproblem?

If yes → DP.

---

# 🟢 1️⃣1️⃣ GREEDY

## 🔍 Trigger Words

- Maximize
    
- Minimize
    
- Interval
    
- Activity selection
    
- Jump game
    

## 🧠 Rule

Local best leads to global best?

Sort first often.

---

# 🟢 1️⃣2️⃣ GRAPH

## 🔍 Trigger Words

- Connected components
    
- Shortest path
    
- Cycle detection
    
- Dependencies
    
- Course schedule
    

## 🧠 Choose

- BFS → shortest path unweighted
    
- DFS → cycle detection
    
- Dijkstra → weighted
    
- Union-Find → connectivity
    

---

# 🚨 HOW TO CLASSIFY IN 60 SECONDS

Ask these 5 questions:

1. Is it array/string based?
    
2. Is it asking for subarray/substring?
    
3. Is it asking for Top K?
    
4. Is it tree/graph structured?
    
5. Is it optimization over overlapping subproblems?
    

One of these will trigger.

---

# 🧠 MASTER PATTERN MAP

```mermaid
flowchart TD
    A[Problem] --> B{Array Based?}
    B -->|Yes| C{Subarray?}
    C -->|Yes| D[Sliding Window]
    C -->|No| E[HashMap / Two Pointers]
    B -->|No| F{Tree?}
    F -->|Yes| G[DFS/BFS]
    F -->|No| H{Optimization?}
    H -->|Yes| I[DP or Greedy]
    H -->|No| J[Graph or Heap]
```

---

# 🏆 FINAL LEVEL THINKING

Top candidates don’t memorize problems.

They recognize:

> "Oh, this is monotonic stack."  
> "This is binary search on answer."  
> "This is prefix sum + hashmap."

Recognition = speed.

---

# 🚀 Now Next Step

Do you want:

1️⃣ I give you a 30-day pattern drill plan?  
2️⃣ We start solving problems but you must identify pattern first?  
3️⃣ I simulate live interview style with hints?  
4️⃣ I teach you how to convert brute force → optimal every time?

Pick wisely. We level up now. 🔥