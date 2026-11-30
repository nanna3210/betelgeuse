---
notion_page_id: 3f5db6aa-17a8-8147-b46a-f869cc1e6d33
---
Absolutely. If your goal is **DSA/interview mastery**, don't learn heap problems randomly. Learn them in increasing difficulty and by **heap pattern**.

# Heap Data Structure — Complete Problem List

## 🟢 Level 1 — Heap Fundamentals

These are the problems you should solve first.

|#|Problem|Main Concept|
|---|---|---|
|1|Implement Min Heap|Heap implementation|
|2|Implement Max Heap|Heap implementation|
|3|Insert into a Heap|Bubble Up|
|4|Delete from a Heap|Bubble Down|
|5|Heapify an Array|Bottom-up heapify|
|6|Build Heap|O(n) heap construction|
|7|Heap Sort|Heap + sorting|
|8|Convert Min Heap to Max Heap|Heapify|
|9|Check if Array Represents a Min Heap|Heap property|
|10|Check if Array Represents a Max Heap|Heap property|

---

# 🟢 Level 2 — Kth Largest / Kth Smallest

This is the category you were just asking about.

|#|Problem|Pattern|
|---|---|---|
|11|Kth Largest Element in an Array|Min Heap|
|12|Kth Smallest Element in an Array|Max Heap|
|13|Kth Largest Element in a Stream|Min Heap|
|14|Kth Smallest Element in a Stream|Max Heap|
|15|K Largest Elements in an Array|Min Heap|
|16|K Smallest Elements in an Array|Max Heap|
|17|K Closest Elements to X|Max Heap|
|18|K Closest Points to Origin|Max Heap|
|19|Kth Largest Element in a Matrix|Min Heap|
|20|Kth Smallest Element in a Sorted Matrix|Max Heap|
|21|Kth Smallest Prime Fraction|Heap|
|22|Kth Largest Sum of Contiguous Subarray|Min Heap|

### ⭐ Important pattern

For **K largest**:

```
Min Heap of size K
```

For **K smallest**:

```
Max Heap of size K
```

Remember this.

---

# 🟢 Level 3 — Top K Frequency Problems

Extremely important for interviews.

|#|Problem|Pattern|
|---|---|---|
|23|Top K Frequent Elements|Min Heap|
|24|Top K Frequent Words|Heap|
|25|Top K Frequent Numbers|Heap|
|26|K Most Frequent Strings|Heap|
|27|K Most Frequent Words with Lexicographical Tie Breaking|Heap + Comparator|
|28|Sort Characters by Frequency|Heap|
|29|Frequency Sort|Heap|
|30|Find K Numbers with Highest Frequency|Heap|

### Pattern

Suppose:

```
A → 10
B → 7
C → 15
D → 3
```

Find top 2.

Maintain:

```
Min Heap size = 2
```

The heap keeps the **best K candidates** while removing the weakest candidate.

---

# 🟡 Level 4 — Two Heap Problems

This is one of the **most important heap patterns**.

Use:

```
Max Heap              Min Heap
   ↓                     ↓
smaller half          larger half
```

|#|Problem|Pattern|
|---|---|---|
|31|Find Median from Data Stream|Two Heaps|
|32|Median in a Running Stream|Two Heaps|
|33|Sliding Window Median|Two Heaps|
|34|Find Median from Integer Stream|Two Heaps|
|35|IPO / Maximize Capital|Two Heaps / Heap|
|36|Maximize Capital with K Projects|Two Heaps|

### Median pattern

For:

```
1 2 3 4 5
```

Maintain:

```
MaxHeap → 1 2
MinHeap → 3 4 5
```

The two heaps allow us to efficiently find the median.

---

# 🟡 Level 5 — Merge K Sorted Things

Another **very important heap pattern**.

|#|Problem|Pattern|
|---|---|---|
|37|Merge K Sorted Arrays|Min Heap|
|38|Merge K Sorted Linked Lists|Min Heap|
|39|Kth Smallest Element in K Sorted Arrays|Min Heap|
|40|Smallest Range Covering Elements from K Lists|Min Heap|
|41|Merge K Sorted Iterators|Min Heap|
|42|Find K Pairs with Smallest Sums|Min Heap|
|43|Find K Pairs with Largest Sums|Max Heap|
|44|Kth Smallest Pair Distance|Heap/Binary Search variants|

### Core idea

Instead of putting **everything** into the heap:

```
K sorted arrays

A → 1 4 7
B → 2 5 8
C → 3 6 9
```

Put only the current smallest element from each array:

```
Heap:

1 → A
2 → B
3 → C
```

Then repeatedly remove the smallest and insert the next element from that same array.

This gives:

```
O(N log K)
```

instead of sorting everything.

---

# 🟡 Level 6 — Scheduling / Greedy + Heap

Very important in product-company interviews.

|#|Problem|Pattern|
|---|---|---|
|45|Meeting Rooms II|Min Heap|
|46|Minimum Number of Meeting Rooms|Min Heap|
|47|Meeting Rooms III|Two Heaps|
|48|Task Scheduler|Max Heap|
|49|Reorganize String|Max Heap|
|50|Rearrange String K Distance Apart|Max Heap|
|51|Rearrange Barcodes|Max Heap|
|52|CPU Task Scheduling|Max Heap|
|53|Minimum Cost to Hire K Workers|Max Heap|
|54|Course Schedule III|Max Heap|
|55|Single-Threaded CPU|Min Heap|
|56|Process Tasks Using Servers|Min Heap|
|57|Schedule Tasks to Servers|Min Heap|
|58|Maximum Performance of a Team|Min/Max Heap|

---

# 🟡 Level 7 — Greedy + Heap

This is where heap becomes more than just "find Kth largest."

|#|Problem|Heap Usage|
|---|---|---|
|59|Last Stone Weight|Max Heap|
|60|Furthest Building You Can Reach|Min Heap|
|61|Minimum Cost to Connect Sticks|Min Heap|
|62|Connect N Ropes with Minimum Cost|Min Heap|
|63|Minimum Cost to Hire K Workers|Max Heap|
|64|Maximum Subsequence Score|Min Heap|
|65|IPO|Min Heap + Max Heap|
|66|Maximum Performance of a Team|Min Heap|
|67|Course Schedule III|Max Heap|
|68|Minimum Number of Refueling Stops|Max Heap|
|69|Advancing Through an Array with Limited Resources|Heap/Greedy|
|70|Smallest Range Covering Elements from K Lists|Min Heap|

---

# 🟠 Level 8 — Heap + Sliding Window

|#|Problem|Pattern|
|---|---|---|
|71|Sliding Window Median|Two Heaps|
|72|Sliding Window Maximum|Usually Deque, not Heap|
|73|Sliding Window Kth Largest|Heap|
|74|Kth Largest Element in a Sliding Window|Heap|
|75|Minimum Cost of Buying Tickets in Windows|Heap variants|

⚠️ Important:

Don't automatically use a heap for every sliding-window problem.

For:

```
Sliding Window Maximum
```

the preferred structure is usually:

```
Monotonic Deque
```

---

# 🟠 Level 9 — Heap + Graph

Heap becomes extremely important in graph algorithms.

|#|Problem|Algorithm|
|---|---|---|
|76|Dijkstra's Shortest Path|Min Heap|
|77|Network Delay Time|Dijkstra + Heap|
|78|Path With Minimum Effort|Heap/Dijkstra|
|79|Cheapest Flights Within K Stops|Heap variants|
|80|Swim in Rising Water|Min Heap|
|81|Minimum Cost to Connect All Points|Prim + Heap|
|82|Prim's MST|Min Heap|
|83|Dijkstra on Grid|Min Heap|
|84|Shortest Path in Weighted Graph|Min Heap|
|85|Kth Shortest Path|Heap|
|86|K Shortest Paths|Heap|
|87|A* Search|Priority Queue|

---

# 🔴 Level 10 — Advanced Heap Problems

These are useful once you are comfortable with the patterns above.

|#|Problem|Concept|
|---|---|---|
|88|Kth Smallest Element in a Sorted Matrix|Heap|
|89|Kth Smallest Number in Multiplication Table|Heap/Binary Search|
|90|Kth Smallest Pair Distance|Heap/Binary Search|
|91|Find K Pairs with Smallest Sums|Heap|
|92|Smallest Range Covering Elements from K Lists|Heap|
|93|Trapping Rain Water II|Min Heap|
|94|The Skyline Problem|Heap + Sweep Line|
|95|Employee Free Time|Heap|
|96|Find Servers That Handled Most Number of Requests|Heap|
|97|Maximum Number of Events That Can Be Attended|Min Heap|
|98|Maximum Number of Events That Can Be Attended II|Heap + DP|
|99|Minimum Interval to Include Each Query|Min Heap|
|100|Design Twitter|Heap + HashMap|
|101|Design a Leaderboard|Heap|
|102|Find Median from Data Stream|Two Heaps|
|103|Sliding Window Median|Two Heaps|
|104|IPO|Two Heaps|
|105|Maximum Performance of a Team|Heap + Greedy|

---

# ⭐ The 10 Heap Patterns You Actually Need

Don't memorize 100 problems. Understand these patterns:

```
                    HEAP
                      │
       ┌──────────────┼──────────────┐
       ↓              ↓              ↓
    Top K          Two Heaps      K-Way Merge
       │              │              │
       ↓              ↓              ↓
 Kth Largest       Median        Merge K Lists
 Kth Smallest      Sliding       Smallest Range
 Top K Frequency   Median        K Pairs
       │
       ├──────────────┐
       ↓              ↓
   Scheduling      Greedy
       │              │
       ↓              ↓
 Meeting Rooms    Last Stone
 Task Scheduler   Connect Ropes
 CPU Scheduling   Refueling
       │
       └──────────────┐
                      ↓
                   Graph
                      │
                      ↓
                 Dijkstra
                 Prim MST
                 Grid Path
```

---

# 🔥 If you're preparing for product companies

I would **not** recommend solving all 105 immediately.

Do these **in this order**:

### Phase 1 — Fundamentals

```
1. Implement Min Heap
2. Implement Max Heap
3. Heapify
4. Heap Sort
```

### Phase 2 — Must Know

```
5. Kth Largest Element
6. Kth Smallest Element
7. Top K Frequent Elements
8. K Closest Points
9. K Largest Elements
10. K Smallest Elements
```

### Phase 3 — Very Important

```
11. Merge K Sorted Lists
12. Merge K Sorted Arrays
13. K Pairs with Smallest Sums
14. Smallest Range Covering K Lists
15. Find Median from Data Stream
16. Sliding Window Median
```

### Phase 4 — Greedy + Heap

```
17. Meeting Rooms II
18. Task Scheduler
19. Reorganize String
20. Last Stone Weight
21. Connect Ropes
22. Minimum Cost to Hire K Workers
23. Course Schedule III
24. Minimum Refueling Stops
25. Furthest Building You Can Reach
```

### Phase 5 — Advanced

```
26. Dijkstra
27. Network Delay Time
28. Trapping Rain Water II
29. Skyline Problem
30. Minimum Interval to Include Each Query
31. Maximum Performance of a Team
32. IPO
33. Smallest Range
```

If you can solve these **30–35 problems while understanding why a heap is required**, you will have covered most of the important heap patterns that repeatedly appear in coding interviews.

**One particularly important connection to your previous question:**  
`2nd largest → 3rd largest → Kth largest → Top K → K closest → K frequent` are not separate concepts. They are variations of the same **"maintain the best K candidates using a heap"** pattern.