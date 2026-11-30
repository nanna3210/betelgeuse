---
notion_page_id: 3f5db6aa-17a8-815f-bb56-d79aa112e72f
---
**practical Algorithm Learning Roadmap** used by many engineers.  
The order matters because each stage builds intuition for the next one.

---

# Algorithm Learning Roadmap

```mermaid
flowchart TD
A[Programming Basics] --> B[Arrays & Strings]
B --> C[HashMap / HashSet]
C --> D[Two Pointer]
D --> E[Sliding Window]
E --> F[Binary Search]
F --> G[Recursion]
G --> H[Backtracking]
H --> I[Dynamic Programming]
I --> J[Trees]
J --> K[Graphs]
K --> L[Greedy Algorithms]
```

---

# Stage 1️⃣ Arrays & Strings

This is where most algorithm learning begins.

### Learn

```
array traversal
string manipulation
index operations
```

### Example Problems

- Reverse array
    
- Find maximum element
    
- Remove duplicates
    

### Why It Matters

Most advanced problems **build on arrays and strings**.

---

# Stage 2️⃣ HashMap / HashSet

This introduces **fast lookups**.

### Idea

```
store → lookup in O(1)
```

### Example Problems

- Two Sum
    
- Frequency counting
    
- Detect duplicates
    

### Visualization

```mermaid
flowchart LR
A[Read number] --> B[Check hashmap]
B --> C{Exists?}
C -->|Yes| D[Answer]
C -->|No| E[Store number]
```

---

# Stage 3️⃣ Two Pointer

Once you understand arrays, you learn **pointer techniques**.

### Idea

Two indices move through the array.

### Example Problems

- Two Sum II
    
- Container With Most Water
    
- Valid Palindrome
    

Visualization

```mermaid
graph LR
A1[1] --- A3[3] --- A5[5] --- A7[7] --- A9[9]

L((Left))
R((Right))
```

---

# Stage 4️⃣ Sliding Window

Now you learn how to process **subarrays efficiently**.

### Idea

Maintain a moving window.

```
[left .... right]
```

### Example Problems

- Longest substring without repeating characters
    
- Maximum sum subarray
    

Visualization

```mermaid
graph LR
A[a] --- B[b] --- C[c] --- D[d] --- E[e]

L((L))
R((R))
```

---

# Stage 5️⃣ Binary Search

Binary search is a powerful technique for **sorted data**.

### Idea

Divide search space by half.

```
O(log n)
```

### Example Problems

- Search in sorted array
    
- First / last occurrence
    
- Peak element
    

Visualization

```mermaid
graph LR
A1[1] --- A3[3] --- A5[5] --- A7[7] --- A9[9]

M((mid))
```

---

# Stage 6️⃣ Recursion

Recursion teaches you **divide-and-conquer thinking**.

### Idea

Function calls itself on smaller problems.

Example

```
factorial
fibonacci
tree traversal
```

Visualization

```mermaid
graph TD
A[f(n)] --> B[f(n-1)]
B --> C[f(n-2)]
```

---

# Stage 7️⃣ Backtracking

Backtracking explores **all possible solutions**.

Used in problems like:

```
permutations
subsets
sudoku
n-queens
```

Visualization

```mermaid
graph TD
A[Start] --> B[Choice 1]
A --> C[Choice 2]

B --> D[Next choice]
C --> E[Next choice]
```

---

# Stage 8️⃣ Dynamic Programming

DP optimizes problems with **overlapping subproblems**.

### Idea

Store results of smaller problems.

Examples

```
fibonacci
knapsack
longest common subsequence
```

Visualization

```mermaid
graph TD
A[F(n)] --> B[F(n-1)]
A --> C[F(n-2)]
```

---

# Stage 9️⃣ Trees

Trees introduce hierarchical structures.

### Learn

```
DFS traversal
BFS traversal
binary search tree
```

Visualization

```mermaid
graph TD
A --> B
A --> C
B --> D
B --> E
```

---

# Stage 🔟 Graphs

Graphs generalize tree structures.

### Learn

```
BFS
DFS
shortest path
cycle detection
```

Visualization

```mermaid
graph TD
A --> B
A --> C
B --> D
C --> D
```

---

# Stage 1️⃣1️⃣ Greedy Algorithms

Greedy algorithms make the **best local decision**.

Examples

```
activity selection
jump game
interval scheduling
```

Visualization

```mermaid
flowchart TD
A[Start] --> B[Choose best option]
B --> C[Update state]
C --> D[Repeat]
```

---

# Most Important Early Topics

If your goal is **interviews**, focus first on:

```
Arrays
HashMap
Two Pointer
Sliding Window
Binary Search
```

These five topics solve a **large percentage of interview questions**.

---

# Suggested Practice Progression

|Stage|Practice Problems|
|---|---|
|Arrays|10–20|
|HashMap|10|
|Two Pointer|10|
|Sliding Window|10|
|Binary Search|10|
|Recursion|10|
|Backtracking|10|
|Dynamic Programming|20+|

---

# Final Advice

The key to mastering algorithms is not memorizing solutions but **recognizing patterns**.

When reading a problem, ask:

```
Is it sorted?
Is it subarray/substring?
Need quick lookup?
Is it combination search?
```

This quickly reveals the correct **algorithm pattern**.

---

If you'd like, I can also show you something extremely helpful for daily practice:

**A 30-Day Algorithm Practice Plan that gradually builds these skills step by step.**