---
notion_page_id: 3f5db6aa-17a8-8167-be8a-e80454c5dbb6
---
# 🎯 The Ultimate DSA Question Sheet (Beginner → Interview Ready)

A single, pattern-wise sheet of ~450 problems (LeetCode numbers, unless noted). Everything below is organised **in the order you should learn it**.

**Legend**
- ⭐ = **Core** problem. If you are short on time, do only the ⭐ ones (~200 problems). This alone is enough for most product-company interviews.
- No star = **Extended**. Do these after the core to become very strong.
- **E / M / H** = Easy / Medium / Hard.
- 🔒 = LeetCode Premium (use the free equivalent on GeeksforGeeks / NeetCode / LintCode).
- Tick the boxes as you go: `- [ ]` → `- [x]`.

---

## 📌 Read This First (Honest Advice)

1. **No sheet is literally "final for 5 years."** But *patterns* don't change. Interview questions are almost always variations of ~20 patterns. This sheet covers all of them. If you can solve every problem here *without looking at the solution*, new questions will feel familiar.
2. **Quality > quantity.** Solving 200 problems deeply (understanding *why* the pattern applies) beats 800 problems copied from editorials.
3. **The 20-30-40 rule:** Think 20 min alone → if stuck, read a hint/the pattern name only → 30 more min → then read the solution, close it, and **re-code it from scratch the next day**.
4. **Keep a notebook** (or a Notion page): for each problem write *pattern used*, *key insight*, *time/space complexity*, *mistake I made*. Revise this notebook weekly.
5. **Spaced revision:** Re-solve every ⭐ problem you struggled with after 3 days, 2 weeks, and 2 months.
6. **Pick ONE language** (C++ / Java / Python) and stay with it. Learn its standard library (arrays, hash map, set, heap, deque, sort with comparator, string builder).
7. **Once you finish this sheet:** don't hunt for new sheets. Instead do (a) mock interviews, (b) 2–3 recent contests (LeetCode weekly), (c) company-specific tagged problems only for the company you're targeting, and (d) revise your notebook.

---

## 🗺️ Suggested Roadmap (approx. 16–20 weeks, 2–3 hrs/day)

| Weeks | Topics |
|-------|--------|
| 0 | Pick a language, learn Big-O, basic recursion |
| 1–2 | Arrays & Hashing, Two Pointers, Sliding Window, Prefix Sum |
| 3 | Binary Search, Sorting |
| 4 | Stack, Monotonic Stack, Queue |
| 5 | Linked List |
| 6–7 | Recursion & Backtracking, Trees, BST |
| 8 | Heap / Priority Queue, Intervals, Greedy |
| 9–11 | Graphs (BFS/DFS, Topo Sort, Union-Find, Dijkstra, MST) |
| 12–15 | Dynamic Programming (the biggest topic; be patient) |
| 16 | Tries, Bit Manipulation, Math |
| 17 | Strings (advanced), Design problems |
| 18+ | Advanced (Segment Tree / BIT), mocks, revision |

---

## 🧠 Pattern Recognition Cheat Sheet

| If you see... | Think... |
|---|---|
| Sorted array, find pair/triplet | Two Pointers |
| Longest/shortest **contiguous** subarray/substring with a condition | Sliding Window |
| "Subarray sum equals K", range sums | Prefix Sum + HashMap |
| Sorted / monotonic search space, "minimum X such that..." | Binary Search (on answer) |
| "Next greater/smaller element" | Monotonic Stack |
| Cycle, middle of list | Fast & Slow pointers |
| "All combinations / permutations / subsets" | Backtracking |
| Top K, K-th largest, streaming median | Heap |
| Shortest path in unweighted graph / grid | BFS |
| Connected components, islands | DFS / BFS / Union-Find |
| Dependencies, ordering, prerequisites | Topological Sort |
| Weighted shortest path | Dijkstra (Bellman-Ford if negative edges) |
| Min cost to connect everything | MST (Kruskal / Prim) |
| Overlapping subproblems + optimal substructure | Dynamic Programming |
| "Max/min number of X you can pick", local choice is safe | Greedy |
| Prefix search / dictionary of words | Trie |
| Single non-duplicate, XOR tricks, subsets of small n (≤20) | Bit Manipulation / Bitmask |
| Merge overlapping / schedule | Intervals (sort by start or end) |

---

## 📊 Complexity Cheat Sheet (Memorise)

| n ≤ | Acceptable complexity |
|---|---|
| 10–11 | O(n!) |
| 20–25 | O(2ⁿ) / bitmask DP |
| 100 | O(n⁴) |
| 500 | O(n³) |
| 5,000 | O(n²) |
| 10⁵ – 10⁶ | O(n log n) or O(n) |
| 10⁹ and above | O(log n) or O(1) |

---

# PART 1 — Foundations

## 1. Arrays & Hashing
*Pattern: HashMap/HashSet for O(1) lookup, frequency counting, in-place array tricks.*

- [ ] ⭐ Two Sum — LC 1 · E
- [ ] ⭐ Contains Duplicate — LC 217 · E
- [ ] ⭐ Valid Anagram — LC 242 · E
- [ ] ⭐ Group Anagrams — LC 49 · M
- [ ] ⭐ Top K Frequent Elements — LC 347 · M
- [ ] ⭐ Product of Array Except Self — LC 238 · M
- [ ] ⭐ Longest Consecutive Sequence — LC 128 · M
- [ ] ⭐ Valid Sudoku — LC 36 · M
- [ ] ⭐ Best Time to Buy and Sell Stock — LC 121 · E
- [ ] ⭐ Maximum Subarray (Kadane) — LC 53 · M
- [ ] ⭐ Maximum Product Subarray — LC 152 · M
- [ ] ⭐ Majority Element (Boyer-Moore) — LC 169 · E
- [ ] ⭐ Move Zeroes — LC 283 · E
- [ ] ⭐ Sort Colors (Dutch Flag) — LC 75 · M
- [ ] ⭐ Rotate Array — LC 189 · M
- [ ] ⭐ Next Permutation — LC 31 · M
- [ ] ⭐ Find the Duplicate Number — LC 287 · M
- [ ] ⭐ First Missing Positive — LC 41 · H
- [ ] ⭐ Encode and Decode Strings 🔒 — LC 271 · M
- [ ] Missing Number — LC 268 · E
- [ ] Find All Duplicates in an Array — LC 442 · M
- [ ] Find All Numbers Disappeared in an Array — LC 448 · E
- [ ] Majority Element II — LC 229 · M
- [ ] Contiguous Array — LC 525 · M
- [ ] 4Sum II — LC 454 · M
- [ ] Isomorphic Strings — LC 205 · E
- [ ] Word Pattern — LC 290 · E
- [ ] Ransom Note — LC 383 · E
- [ ] Intersection of Two Arrays II — LC 350 · E
- [ ] Sort Characters By Frequency — LC 451 · M
- [ ] Best Time to Buy and Sell Stock II — LC 122 · M
- [ ] Merge Sorted Array — LC 88 · E
- [ ] Remove Duplicates from Sorted Array — LC 26 · E
- [ ] Remove Element — LC 27 · E
- [ ] Pascal's Triangle — LC 118 · E

## 2. Two Pointers
*Pattern: Two indices moving toward each other or in the same direction. Often needs a sorted array.*

- [ ] ⭐ Valid Palindrome — LC 125 · E
- [ ] ⭐ Two Sum II (Sorted) — LC 167 · M
- [ ] ⭐ 3Sum — LC 15 · M
- [ ] ⭐ Container With Most Water — LC 11 · M
- [ ] ⭐ Trapping Rain Water — LC 42 · H
- [ ] ⭐ 3Sum Closest — LC 16 · M
- [ ] 4Sum — LC 18 · M
- [ ] Squares of a Sorted Array — LC 977 · E
- [ ] Boats to Save People — LC 881 · M
- [ ] Valid Palindrome II — LC 680 · E
- [ ] Reverse String — LC 344 · E
- [ ] Sort Array By Parity — LC 905 · E
- [ ] Number of Subsequences That Satisfy the Given Sum Condition — LC 1498 · M
- [ ] Minimum Length of String After Deleting Similar Ends — LC 1750 · M

## 3. Sliding Window
*Pattern: Expand right pointer, shrink left pointer while condition breaks. Fixed-size & variable-size windows.*

- [ ] ⭐ Longest Substring Without Repeating Characters — LC 3 · M
- [ ] ⭐ Longest Repeating Character Replacement — LC 424 · M
- [ ] ⭐ Permutation in String — LC 567 · M
- [ ] ⭐ Minimum Window Substring — LC 76 · H
- [ ] ⭐ Sliding Window Maximum — LC 239 · H
- [ ] ⭐ Find All Anagrams in a String — LC 438 · M
- [ ] ⭐ Max Consecutive Ones III — LC 1004 · M
- [ ] ⭐ Minimum Size Subarray Sum — LC 209 · M
- [ ] ⭐ Fruit Into Baskets — LC 904 · M
- [ ] Maximum Average Subarray I — LC 643 · E
- [ ] Longest Subarray of 1's After Deleting One Element — LC 1493 · M
- [ ] Count Number of Nice Subarrays — LC 1248 · M
- [ ] Subarrays with K Different Integers — LC 992 · H
- [ ] Minimum Operations to Reduce X to Zero — LC 1658 · M
- [ ] Maximum Points You Can Obtain from Cards — LC 1423 · M
- [ ] Longest Substring with At Most K Distinct Characters 🔒 — LC 340 · M
- [ ] Substring with Concatenation of All Words — LC 30 · H
- [ ] Get Equal Substrings Within Budget — LC 1208 · M
- [ ] Replace the Substring for Balanced String — LC 1234 · M
- [ ] Number of Substrings Containing All Three Characters — LC 1358 · M

## 4. Prefix Sum / Difference Array
*Pattern: Precompute cumulative sums so any range query is O(1).*

- [ ] ⭐ Subarray Sum Equals K — LC 560 · M
- [ ] ⭐ Range Sum Query – Immutable — LC 303 · E
- [ ] ⭐ Range Sum Query 2D – Immutable — LC 304 · M
- [ ] ⭐ Continuous Subarray Sum — LC 523 · M
- [ ] ⭐ Subarray Sums Divisible by K — LC 974 · M
- [ ] Find Pivot Index — LC 724 · E
- [ ] Corporate Flight Bookings (difference array) — LC 1109 · M
- [ ] Car Pooling — LC 1094 · M
- [ ] Maximum Size Subarray Sum Equals k 🔒 — LC 325 · M
- [ ] Number of Submatrices That Sum to Target — LC 1074 · H

## 5. Binary Search
*Pattern: Halve the search space. Also **binary search on answer** (monotonic yes/no function).*

**Classic**
- [ ] ⭐ Binary Search — LC 704 · E
- [ ] ⭐ Search Insert Position — LC 35 · E
- [ ] ⭐ Find First and Last Position of Element in Sorted Array — LC 34 · M
- [ ] ⭐ Search in Rotated Sorted Array — LC 33 · M
- [ ] ⭐ Find Minimum in Rotated Sorted Array — LC 153 · M
- [ ] ⭐ Search a 2D Matrix — LC 74 · M
- [ ] ⭐ Find Peak Element — LC 162 · M
- [ ] Search in Rotated Sorted Array II — LC 81 · M
- [ ] Find Minimum in Rotated Sorted Array II — LC 154 · H
- [ ] Single Element in a Sorted Array — LC 540 · M
- [ ] Sqrt(x) — LC 69 · E
- [ ] Search a 2D Matrix II — LC 240 · M
- [ ] Time Based Key-Value Store — LC 981 · M
- [ ] Peak Index in a Mountain Array — LC 852 · M
- [ ] Find K Closest Elements — LC 658 · M
- [ ] Kth Smallest Element in a Sorted Matrix — LC 378 · M

**Binary Search on Answer**
- [ ] ⭐ Koko Eating Bananas — LC 875 · M
- [ ] ⭐ Capacity To Ship Packages Within D Days — LC 1011 · M
- [ ] ⭐ Split Array Largest Sum — LC 410 · H
- [ ] ⭐ Median of Two Sorted Arrays — LC 4 · H
- [ ] Minimum Number of Days to Make m Bouquets — LC 1482 · M
- [ ] Magnetic Force Between Two Balls (Aggressive Cows) — LC 1552 · M
- [ ] Find the Smallest Divisor Given a Threshold — LC 1283 · M
- [ ] Minimize Max Distance to Gas Station 🔒 — LC 774 · H
- [ ] Book Allocation / Painter's Partition — GFG · H
- [ ] Kth Smallest Number in Multiplication Table — LC 668 · H
- [ ] Find K-th Smallest Pair Distance — LC 719 · H

## 6. Sorting & Selection
- [ ] ⭐ Sort an Array (implement Merge Sort & Quick Sort) — LC 912 · M
- [ ] ⭐ Kth Largest Element in an Array (Quickselect) — LC 215 · M
- [ ] ⭐ Largest Number — LC 179 · M
- [ ] ⭐ Count of Smaller Numbers After Self (merge sort) — LC 315 · H
- [ ] Reverse Pairs — LC 493 · H
- [ ] H-Index — LC 274 · M
- [ ] Wiggle Sort II — LC 324 · M
- [ ] Relative Sort Array — LC 1122 · E
- [ ] Maximum Gap (Radix / Bucket) — LC 164 · H
- [ ] Count Inversions — GFG · M

---

# PART 2 — Linear Data Structures

## 7. Stack
*Pattern: LIFO, matching pairs, expression evaluation, undo.*

- [ ] ⭐ Valid Parentheses — LC 20 · E
- [ ] ⭐ Min Stack — LC 155 · M
- [ ] ⭐ Evaluate Reverse Polish Notation — LC 150 · M
- [ ] ⭐ Generate Parentheses — LC 22 · M
- [ ] ⭐ Decode String — LC 394 · M
- [ ] ⭐ Basic Calculator II — LC 227 · M
- [ ] Basic Calculator — LC 224 · H
- [ ] Simplify Path — LC 71 · M
- [ ] Implement Queue using Stacks — LC 232 · E
- [ ] Implement Stack using Queues — LC 225 · E
- [ ] Remove All Adjacent Duplicates In String — LC 1047 · E
- [ ] Longest Valid Parentheses — LC 32 · H
- [ ] Minimum Remove to Make Valid Parentheses — LC 1249 · M
- [ ] Valid Parenthesis String — LC 678 · M
- [ ] Backspace String Compare — LC 844 · E
- [ ] Asteroid Collision — LC 735 · M
- [ ] Flatten Nested List Iterator — LC 341 · M

## 8. Monotonic Stack
*Pattern: Keep the stack sorted to find next/previous greater/smaller in O(n).*

- [ ] ⭐ Daily Temperatures — LC 739 · M
- [ ] ⭐ Next Greater Element I — LC 496 · E
- [ ] ⭐ Next Greater Element II (circular) — LC 503 · M
- [ ] ⭐ Largest Rectangle in Histogram — LC 84 · H
- [ ] ⭐ Maximal Rectangle — LC 85 · H
- [ ] ⭐ Car Fleet — LC 853 · M
- [ ] ⭐ Sum of Subarray Minimums — LC 907 · M
- [ ] ⭐ Remove K Digits — LC 402 · M
- [ ] Online Stock Span — LC 901 · M
- [ ] Remove Duplicate Letters — LC 316 · M
- [ ] 132 Pattern — LC 456 · M
- [ ] Sum of Subarray Ranges — LC 2104 · M
- [ ] Trapping Rain Water (stack approach) — LC 42 · H
- [ ] Steps to Make Array Non-decreasing — LC 2289 · M
- [ ] Maximum Width Ramp — LC 962 · M

## 9. Queue & Deque
- [ ] ⭐ Sliding Window Maximum (deque) — LC 239 · H
- [ ] Design Circular Queue — LC 622 · M
- [ ] Number of Recent Calls — LC 933 · E
- [ ] Shortest Subarray with Sum at Least K — LC 862 · H
- [ ] Constrained Subsequence Sum — LC 1425 · H
- [ ] Longest Continuous Subarray With Abs Diff ≤ Limit — LC 1438 · M
- [ ] Dota2 Senate — LC 649 · M
- [ ] Time Needed to Buy Tickets — LC 2073 · E

## 10. Linked List
*Pattern: Dummy node, fast & slow pointers, in-place reversal.*

- [ ] ⭐ Reverse Linked List — LC 206 · E
- [ ] ⭐ Merge Two Sorted Lists — LC 21 · E
- [ ] ⭐ Linked List Cycle — LC 141 · E
- [ ] ⭐ Linked List Cycle II — LC 142 · M
- [ ] ⭐ Middle of the Linked List — LC 876 · E
- [ ] ⭐ Remove Nth Node From End of List — LC 19 · M
- [ ] ⭐ Reorder List — LC 143 · M
- [ ] ⭐ Palindrome Linked List — LC 234 · E
- [ ] ⭐ Intersection of Two Linked Lists — LC 160 · E
- [ ] ⭐ Add Two Numbers — LC 2 · M
- [ ] ⭐ Copy List with Random Pointer — LC 138 · M
- [ ] ⭐ Reverse Nodes in k-Group — LC 25 · H
- [ ] ⭐ Merge k Sorted Lists — LC 23 · H
- [ ] ⭐ Sort List (merge sort) — LC 148 · M
- [ ] ⭐ LRU Cache — LC 146 · M
- [ ] Reverse Linked List II — LC 92 · M
- [ ] Swap Nodes in Pairs — LC 24 · M
- [ ] Rotate List — LC 61 · M
- [ ] Remove Duplicates from Sorted List — LC 83 · E
- [ ] Remove Duplicates from Sorted List II — LC 82 · M
- [ ] Odd Even Linked List — LC 328 · M
- [ ] Partition List — LC 86 · M
- [ ] Remove Linked List Elements — LC 203 · E
- [ ] Add Two Numbers II — LC 445 · M
- [ ] Delete Node in a Linked List — LC 237 · M
- [ ] Flatten a Multilevel Doubly Linked List — LC 430 · M
- [ ] LFU Cache — LC 460 · H
- [ ] Insertion Sort List — LC 147 · M
- [ ] Split Linked List in Parts — LC 725 · M
- [ ] Design Linked List — LC 707 · M

---

# PART 3 — Recursion, Trees & Heaps

## 11. Recursion & Backtracking
*Pattern: Choose → Explore → Un-choose. Draw the recursion tree first!*

**Subsets / Combinations / Permutations**
- [ ] ⭐ Subsets — LC 78 · M
- [ ] ⭐ Subsets II (with duplicates) — LC 90 · M
- [ ] ⭐ Permutations — LC 46 · M
- [ ] ⭐ Permutations II — LC 47 · M
- [ ] ⭐ Combinations — LC 77 · M
- [ ] ⭐ Combination Sum — LC 39 · M
- [ ] ⭐ Combination Sum II — LC 40 · M
- [ ] Combination Sum III — LC 216 · M
- [ ] ⭐ Letter Combinations of a Phone Number — LC 17 · M
- [ ] Letter Case Permutation — LC 784 · M
- [ ] Gray Code — LC 89 · M
- [ ] Beautiful Arrangement — LC 526 · M

**String / Grid Backtracking**
- [ ] ⭐ Palindrome Partitioning — LC 131 · M
- [ ] ⭐ Word Search — LC 79 · M
- [ ] ⭐ N-Queens — LC 51 · H
- [ ] N-Queens II — LC 52 · H
- [ ] ⭐ Restore IP Addresses — LC 93 · M
- [ ] Word Search II (Trie + backtracking) — LC 212 · H
- [ ] Sudoku Solver — LC 37 · H
- [ ] Expression Add Operators — LC 282 · H
- [ ] Partition to K Equal Sum Subsets — LC 698 · M
- [ ] Matchsticks to Square — LC 473 · M
- [ ] Generate Parentheses — LC 22 · M
- [ ] Unique Paths III — LC 980 · H
- [ ] Rat in a Maze — GFG · M
- [ ] Pow(x, n) (fast exponentiation) — LC 50 · M
- [ ] Kth Permutation Sequence — LC 60 · H

## 12. Binary Trees
*Pattern: Most tree problems = DFS with return value (post-order) or BFS with level tracking.*

**Traversals**
- [ ] ⭐ Binary Tree Inorder Traversal (recursive + iterative) — LC 94 · E
- [ ] ⭐ Binary Tree Preorder Traversal — LC 144 · E
- [ ] ⭐ Binary Tree Postorder Traversal — LC 145 · E
- [ ] ⭐ Binary Tree Level Order Traversal — LC 102 · M
- [ ] ⭐ Binary Tree Zigzag Level Order Traversal — LC 103 · M
- [ ] ⭐ Binary Tree Right Side View — LC 199 · M
- [ ] Vertical Order Traversal of a Binary Tree — LC 987 · H
- [ ] Binary Tree Level Order Traversal II — LC 107 · M
- [ ] Average of Levels in Binary Tree — LC 637 · E
- [ ] Boundary Traversal / Top View / Bottom View — GFG · M
- [ ] Morris Traversal (O(1) space inorder) — concept · M

**Properties / Recursion**
- [ ] ⭐ Maximum Depth of Binary Tree — LC 104 · E
- [ ] ⭐ Invert Binary Tree — LC 226 · E
- [ ] ⭐ Same Tree — LC 100 · E
- [ ] ⭐ Symmetric Tree — LC 101 · E
- [ ] ⭐ Subtree of Another Tree — LC 572 · E
- [ ] ⭐ Diameter of Binary Tree — LC 543 · E
- [ ] ⭐ Balanced Binary Tree — LC 110 · E
- [ ] ⭐ Count Good Nodes in Binary Tree — LC 1448 · M
- [ ] ⭐ Lowest Common Ancestor of a Binary Tree — LC 236 · M
- [ ] ⭐ Binary Tree Maximum Path Sum — LC 124 · H
- [ ] ⭐ Construct Binary Tree from Preorder and Inorder — LC 105 · M
- [ ] ⭐ Serialize and Deserialize Binary Tree — LC 297 · H
- [ ] ⭐ Flatten Binary Tree to Linked List — LC 114 · M
- [ ] Construct Binary Tree from Inorder and Postorder — LC 106 · M
- [ ] Path Sum — LC 112 · E
- [ ] Path Sum II — LC 113 · M
- [ ] Path Sum III — LC 437 · M
- [ ] Sum Root to Leaf Numbers — LC 129 · M
- [ ] Minimum Depth of Binary Tree — LC 111 · E
- [ ] Populating Next Right Pointers in Each Node — LC 116 · M
- [ ] Maximum Width of Binary Tree — LC 662 · M
- [ ] All Nodes Distance K in Binary Tree — LC 863 · M
- [ ] Amount of Time for Binary Tree to Be Infected — LC 2385 · M
- [ ] Longest ZigZag Path in a Binary Tree — LC 1372 · M
- [ ] Binary Tree Cameras — LC 968 · H
- [ ] House Robber III — LC 337 · M
- [ ] Distribute Coins in Binary Tree — LC 979 · M
- [ ] Lowest Common Ancestor of Deepest Leaves — LC 1123 · M
- [ ] Find Duplicate Subtrees — LC 652 · M
- [ ] Count Complete Tree Nodes — LC 222 · E
- [ ] Binary Tree Paths — LC 257 · E
- [ ] Cousins in Binary Tree — LC 993 · E
- [ ] Delete Nodes And Return Forest — LC 1110 · M
- [ ] Sum of Left Leaves — LC 404 · E
- [ ] Merge Two Binary Trees — LC 617 · E

## 13. Binary Search Trees
- [ ] ⭐ Validate Binary Search Tree — LC 98 · M
- [ ] ⭐ Kth Smallest Element in a BST — LC 230 · M
- [ ] ⭐ Lowest Common Ancestor of a BST — LC 235 · M
- [ ] ⭐ Insert into a BST — LC 701 · M
- [ ] ⭐ Delete Node in a BST — LC 450 · M
- [ ] ⭐ Convert Sorted Array to Height-Balanced BST — LC 108 · E
- [ ] ⭐ Binary Search Tree Iterator — LC 173 · M
- [ ] Search in a BST — LC 700 · E
- [ ] Recover Binary Search Tree — LC 99 · M
- [ ] Two Sum IV – Input is a BST — LC 653 · E
- [ ] Unique Binary Search Trees — LC 96 · M
- [ ] Unique Binary Search Trees II — LC 95 · M
- [ ] Convert Sorted List to BST — LC 109 · M
- [ ] Trim a Binary Search Tree — LC 669 · M
- [ ] Inorder Successor in BST 🔒 — LC 285 · M
- [ ] Largest BST Subtree 🔒 — LC 333 · M
- [ ] Minimum Absolute Difference in BST — LC 530 · E
- [ ] Balance a Binary Search Tree — LC 1382 · M
- [ ] Construct BST from Preorder Traversal — LC 1008 · M

## 14. Heap / Priority Queue
*Pattern: Top-K, K-way merge, running median, scheduling.*

- [ ] ⭐ Kth Largest Element in a Stream — LC 703 · E
- [ ] ⭐ Kth Largest Element in an Array — LC 215 · M
- [ ] ⭐ Last Stone Weight — LC 1046 · E
- [ ] ⭐ K Closest Points to Origin — LC 973 · M
- [ ] ⭐ Task Scheduler — LC 621 · M
- [ ] ⭐ Find Median from Data Stream — LC 295 · H
- [ ] ⭐ Merge k Sorted Lists — LC 23 · H
- [ ] ⭐ Top K Frequent Elements — LC 347 · M
- [ ] ⭐ Reorganize String — LC 767 · M
- [ ] ⭐ Design Twitter — LC 355 · M
- [ ] ⭐ Meeting Rooms II — LC 253 · M
- [ ] Top K Frequent Words — LC 692 · M
- [ ] Find K Pairs with Smallest Sums — LC 373 · M
- [ ] Kth Smallest Element in a Sorted Matrix — LC 378 · M
- [ ] Ugly Number II — LC 264 · M
- [ ] Super Ugly Number — LC 313 · M
- [ ] Smallest Range Covering Elements from K Lists — LC 632 · H
- [ ] Sliding Window Median — LC 480 · H
- [ ] IPO — LC 502 · H
- [ ] Furthest Building You Can Reach — LC 1642 · M
- [ ] Minimum Cost to Connect Sticks 🔒 — LC 1167 · M
- [ ] Single-Threaded CPU — LC 1834 · M
- [ ] Seat Reservation Manager — LC 1845 · M
- [ ] Longest Happy String — LC 1405 · M
- [ ] Maximum Performance of a Team — LC 1383 · H
- [ ] Minimum Number of Refueling Stops — LC 871 · H
- [ ] Sort Characters By Frequency — LC 451 · M
- [ ] Rearrange String k Distance Apart 🔒 — LC 358 · H
- [ ] Find K-th Smallest Pair Distance — LC 719 · H
- [ ] Maximum Product After K Increments — LC 2233 · M

---

# PART 4 — Graphs

## 15. Graph Basics: DFS / BFS on Grids & Adjacency Lists
*Pattern: Visited set, queue for BFS, recursion/stack for DFS. On grids: 4 (or 8) directions.*

- [ ] ⭐ Number of Islands — LC 200 · M
- [ ] ⭐ Max Area of Island — LC 695 · M
- [ ] ⭐ Clone Graph — LC 133 · M
- [ ] ⭐ Pacific Atlantic Water Flow — LC 417 · M
- [ ] ⭐ Surrounded Regions — LC 130 · M
- [ ] ⭐ Rotting Oranges (multi-source BFS) — LC 994 · M
- [ ] ⭐ Walls and Gates 🔒 — LC 286 · M
- [ ] ⭐ 01 Matrix — LC 542 · M
- [ ] ⭐ Word Ladder — LC 127 · H
- [ ] ⭐ Number of Provinces — LC 547 · M
- [ ] Flood Fill — LC 733 · E
- [ ] Number of Enclaves — LC 1020 · M
- [ ] Shortest Path in Binary Matrix — LC 1091 · M
- [ ] Open the Lock — LC 752 · M
- [ ] Snakes and Ladders — LC 909 · M
- [ ] Keys and Rooms — LC 841 · M
- [ ] Find if Path Exists in Graph — LC 1971 · E
- [ ] Find the Town Judge — LC 997 · E
- [ ] Number of Distinct Islands 🔒 — LC 694 · M
- [ ] Making A Large Island — LC 827 · H
- [ ] Word Ladder II — LC 126 · H
- [ ] Detonate the Maximum Bombs — LC 2101 · M
- [ ] Minimum Knight Moves 🔒 — LC 1197 · M
- [ ] Jump Game III — LC 1306 · M
- [ ] Minesweeper — LC 529 · M
- [ ] Shortest Bridge — LC 934 · M
- [ ] As Far from Land as Possible — LC 1162 · M
- [ ] Course Schedule IV — LC 1462 · M
- [ ] Evaluate Division — LC 399 · M
- [ ] Shortest Path Visiting All Nodes — LC 847 · H

## 16. Cycle Detection, Bipartite & Topological Sort
*Pattern: Kahn's algorithm (BFS with indegree) or DFS with 3 colours.*

- [ ] ⭐ Course Schedule — LC 207 · M
- [ ] ⭐ Course Schedule II — LC 210 · M
- [ ] ⭐ Alien Dictionary 🔒 — LC 269 · H
- [ ] ⭐ Is Graph Bipartite? — LC 785 · M
- [ ] ⭐ Find Eventual Safe States — LC 802 · M
- [ ] Possible Bipartition — LC 886 · M
- [ ] Minimum Height Trees — LC 310 · M
- [ ] Parallel Courses 🔒 — LC 1136 · M
- [ ] Sequence Reconstruction — LC 444 · M
- [ ] Longest Increasing Path in a Matrix — LC 329 · H
- [ ] Sort Items by Groups Respecting Dependencies — LC 1203 · H
- [ ] Reconstruct Itinerary (Eulerian path) — LC 332 · H
- [ ] Course Schedule III — LC 630 · H
- [ ] Find All Possible Recipes from Given Supplies — LC 2115 · M

## 17. Union-Find (Disjoint Set Union)
*Pattern: Connected components, cycle detection in undirected graph, dynamic connectivity. Learn path compression + union by rank.*

- [ ] ⭐ Redundant Connection — LC 684 · M
- [ ] ⭐ Number of Connected Components in an Undirected Graph 🔒 — LC 323 · M
- [ ] ⭐ Graph Valid Tree 🔒 — LC 261 · M
- [ ] ⭐ Accounts Merge — LC 721 · M
- [ ] ⭐ Most Stones Removed with Same Row or Column — LC 947 · M
- [ ] Satisfiability of Equality Equations — LC 990 · M
- [ ] Number of Islands II 🔒 — LC 305 · H
- [ ] Redundant Connection II — LC 685 · H
- [ ] Smallest String With Swaps — LC 1202 · M
- [ ] Regions Cut By Slashes — LC 959 · M
- [ ] Longest Consecutive Sequence (DSU approach) — LC 128 · M
- [ ] Swim in Rising Water — LC 778 · H
- [ ] Number of Operations to Make Network Connected — LC 1319 · M
- [ ] Making A Large Island (DSU approach) — LC 827 · H
- [ ] Remove Max Number of Edges to Keep Graph Fully Traversable — LC 1579 · H

## 18. Shortest Paths & MST
*Pattern: Dijkstra (heap) for non-negative weights, Bellman-Ford for negative/K-edges, Floyd-Warshall for all-pairs, Kruskal/Prim for MST.*

- [ ] ⭐ Network Delay Time (Dijkstra) — LC 743 · M
- [ ] ⭐ Cheapest Flights Within K Stops (Bellman-Ford/BFS) — LC 787 · M
- [ ] ⭐ Path With Minimum Effort — LC 1631 · M
- [ ] ⭐ Swim in Rising Water — LC 778 · H
- [ ] ⭐ Min Cost to Connect All Points (MST) — LC 1584 · M
- [ ] Path with Maximum Probability — LC 1514 · M
- [ ] Find the City With the Smallest Number of Neighbors (Floyd-Warshall) — LC 1334 · M
- [ ] Number of Ways to Arrive at Destination — LC 1976 · M
- [ ] Shortest Path with Alternating Colors — LC 1129 · M
- [ ] Minimum Cost to Make at Least One Valid Path in a Grid (0-1 BFS) — LC 1368 · H
- [ ] Reachable Nodes In Subdivided Graph — LC 882 · H
- [ ] Connecting Cities With Minimum Cost 🔒 — LC 1135 · M
- [ ] Critical Connections in a Network (Tarjan's bridges) — LC 1192 · H
- [ ] Find Critical and Pseudo-Critical Edges in MST — LC 1489 · H
- [ ] Bellman-Ford / Negative Cycle Detection — GFG · M
- [ ] Articulation Points — GFG · H
- [ ] Strongly Connected Components (Kosaraju / Tarjan) — GFG · H
- [ ] Shortest Path in a Weighted Grid (Dijkstra on grid) — Concept · M
- [ ] Minimum Cost to Reach Destination in Time — LC 1928 · H
- [ ] Minimum Obstacle Removal to Reach Corner — LC 2290 · H

---

# PART 5 — Dynamic Programming

> **How to approach every DP problem:**
> 1. Define the state (what does `dp[i]` / `dp[i][j]` mean in words?)
> 2. Write the recurrence / transition
> 3. Base cases
> 4. Order of computation
> 5. Recursion + memo → Bottom-up tabulation → Space optimisation

## 19. 1-D DP (Fibonacci style / Linear)
- [ ] ⭐ Climbing Stairs — LC 70 · E
- [ ] ⭐ Min Cost Climbing Stairs — LC 746 · E
- [ ] ⭐ House Robber — LC 198 · M
- [ ] ⭐ House Robber II — LC 213 · M
- [ ] ⭐ Decode Ways — LC 91 · M
- [ ] ⭐ Jump Game — LC 55 · M
- [ ] ⭐ Jump Game II — LC 45 · M
- [ ] ⭐ Word Break — LC 139 · M
- [ ] ⭐ Longest Palindromic Substring — LC 5 · M
- [ ] ⭐ Palindromic Substrings — LC 647 · M
- [ ] Fibonacci Number — LC 509 · E
- [ ] N-th Tribonacci Number — LC 1137 · E
- [ ] Delete and Earn — LC 740 · M
- [ ] Integer Break — LC 343 · M
- [ ] Maximum Sum Circular Subarray — LC 918 · M
- [ ] Word Break II — LC 140 · H
- [ ] Domino and Tromino Tiling — LC 790 · M
- [ ] Paint House 🔒 — LC 256 · M
- [ ] Arithmetic Slices — LC 413 · M
- [ ] Counting Bits — LC 338 · E
- [ ] Ugly Number II (DP approach) — LC 264 · M
- [ ] Solving Questions With Brainpower — LC 2140 · M
- [ ] Minimum Cost For Tickets — LC 983 · M
- [ ] Knight Dialer — LC 935 · M

## 20. Knapsack Family (0/1, Unbounded, Subset Sum)
- [ ] ⭐ Coin Change — LC 322 · M
- [ ] ⭐ Coin Change II — LC 518 · M
- [ ] ⭐ Partition Equal Subset Sum — LC 416 · M
- [ ] ⭐ Target Sum — LC 494 · M
- [ ] ⭐ Perfect Squares — LC 279 · M
- [ ] ⭐ Combination Sum IV — LC 377 · M
- [ ] ⭐ Ones and Zeroes — LC 474 · M
- [ ] Last Stone Weight II — LC 1049 · M
- [ ] 0/1 Knapsack — GFG · M
- [ ] Unbounded Knapsack / Rod Cutting — GFG · M
- [ ] Minimum Subset Sum Difference — GFG · M
- [ ] Count Subsets with Given Sum — GFG · M
- [ ] Profitable Schemes — LC 879 · H
- [ ] Number of Dice Rolls With Target Sum — LC 1155 · M
- [ ] Partition to K Equal Sum Subsets (bitmask) — LC 698 · M

## 21. LIS Pattern
- [ ] ⭐ Longest Increasing Subsequence (O(n²) and O(n log n)) — LC 300 · M
- [ ] ⭐ Number of Longest Increasing Subsequence — LC 673 · M
- [ ] ⭐ Russian Doll Envelopes — LC 354 · H
- [ ] ⭐ Largest Divisible Subset — LC 368 · M
- [ ] Longest String Chain — LC 1048 · M
- [ ] Maximum Length of Pair Chain — LC 646 · M
- [ ] Longest Bitonic Subsequence — GFG · M
- [ ] Maximum Sum Increasing Subsequence — GFG · M
- [ ] Longest Arithmetic Subsequence — LC 1027 · M
- [ ] Minimum Deletions to Make Array a Mountain — LC 1671 · H
- [ ] Longest Increasing Subsequence II — LC 2407 · H

## 22. Grid / 2-D DP
- [ ] ⭐ Unique Paths — LC 62 · M
- [ ] ⭐ Unique Paths II — LC 63 · M
- [ ] ⭐ Minimum Path Sum — LC 64 · M
- [ ] ⭐ Triangle — LC 120 · M
- [ ] ⭐ Maximal Square — LC 221 · M
- [ ] ⭐ Minimum Falling Path Sum — LC 931 · M
- [ ] ⭐ Cherry Pickup II — LC 1463 · H
- [ ] Count Square Submatrices with All Ones — LC 1277 · M
- [ ] Dungeon Game — LC 174 · H
- [ ] Cherry Pickup — LC 741 · H
- [ ] Out of Boundary Paths — LC 576 · M
- [ ] Knight Probability in Chessboard — LC 688 · M
- [ ] Longest Increasing Path in a Matrix — LC 329 · H
- [ ] Number of Paths with Max Score — LC 1301 · H
- [ ] Minimum Cost Path (Dijkstra vs DP) — GFG · M

## 23. String DP (Two-string / Subsequence)
- [ ] ⭐ Longest Common Subsequence — LC 1143 · M
- [ ] ⭐ Edit Distance — LC 72 · H
- [ ] ⭐ Distinct Subsequences — LC 115 · H
- [ ] ⭐ Interleaving String — LC 97 · M
- [ ] ⭐ Regular Expression Matching — LC 10 · H
- [ ] ⭐ Wildcard Matching — LC 44 · H
- [ ] ⭐ Longest Palindromic Subsequence — LC 516 · M
- [ ] ⭐ Palindrome Partitioning II — LC 132 · H
- [ ] Shortest Common Supersequence — LC 1092 · H
- [ ] Minimum Insertion Steps to Make a String Palindrome — LC 1312 · H
- [ ] Delete Operation for Two Strings — LC 583 · M
- [ ] Minimum ASCII Delete Sum for Two Strings — LC 712 · M
- [ ] Is Subsequence — LC 392 · E
- [ ] Longest Repeating Subsequence — GFG · M
- [ ] Count Different Palindromic Subsequences — LC 730 · H
- [ ] Uncrossed Lines — LC 1035 · M
- [ ] Longest Common Substring — GFG · M

## 24. Stock Buy/Sell Series (State Machine DP)
- [ ] ⭐ Best Time to Buy and Sell Stock — LC 121 · E
- [ ] ⭐ Best Time to Buy and Sell Stock II — LC 122 · M
- [ ] ⭐ Best Time to Buy and Sell Stock III — LC 123 · H
- [ ] ⭐ Best Time to Buy and Sell Stock IV — LC 188 · H
- [ ] ⭐ Best Time to Buy and Sell Stock with Cooldown — LC 309 · M
- [ ] ⭐ Best Time to Buy and Sell Stock with Transaction Fee — LC 714 · M

## 25. Interval / Partition DP
- [ ] ⭐ Burst Balloons — LC 312 · H
- [ ] ⭐ Minimum Cost to Cut a Stick — LC 1547 · H
- [ ] ⭐ Matrix Chain Multiplication — GFG · H
- [ ] Palindrome Partitioning III — LC 1278 · H
- [ ] Strange Printer — LC 664 · H
- [ ] Remove Boxes — LC 546 · H
- [ ] Minimum Score Triangulation of Polygon — LC 1039 · M
- [ ] Guess Number Higher or Lower II — LC 375 · M
- [ ] Stone Game / Predict the Winner — LC 877 / 486 · M
- [ ] Egg Dropping Puzzle / Super Egg Drop — LC 887 · H
- [ ] Split Array Largest Sum (DP approach) — LC 410 · H
- [ ] Maximum Profit in Job Scheduling — LC 1235 · H
- [ ] Minimum Difficulty of a Job Schedule — LC 1335 · H
- [ ] Boolean Parenthesization — GFG · H

## 26. Bitmask DP
- [ ] ⭐ Shortest Path Visiting All Nodes — LC 847 · H
- [ ] ⭐ Traveling Salesman Problem — GFG · H
- [ ] Smallest Sufficient Team — LC 1125 · H
- [ ] Number of Ways to Wear Different Hats — LC 1434 · H
- [ ] Partition to K Equal Sum Subsets — LC 698 · M
- [ ] Maximum Students Taking Exam — LC 1349 · H
- [ ] Minimum Number of Work Sessions — LC 1986 · M
- [ ] Find the Shortest Superstring — LC 943 · H
- [ ] Beautiful Arrangement — LC 526 · M
- [ ] Can I Win — LC 464 · M

## 27. DP on Trees / Digit DP / Misc
- [ ] ⭐ House Robber III — LC 337 · M
- [ ] Binary Tree Cameras — LC 968 · H
- [ ] Diameter of Binary Tree — LC 543 · E
- [ ] Unique Binary Search Trees — LC 96 · M
- [ ] Sum of Distances in Tree (rerooting) — LC 834 · H
- [ ] Number of Digit One — LC 233 · H
- [ ] Numbers With Repeated Digits — LC 1012 · H
- [ ] Count Numbers with Unique Digits — LC 357 · M
- [ ] Numbers At Most N Given Digit Set — LC 902 · H
- [ ] Frog Jump — LC 403 · H
- [ ] Longest Valid Parentheses — LC 32 · H
- [ ] Count Vowels Permutation — LC 1220 · H
- [ ] Number of Ways to Form a Target String Given a Dictionary — LC 1639 · H
- [ ] Freedom Trail — LC 514 · H

---

# PART 6 — More Patterns

## 28. Greedy
*Pattern: Make the locally optimal choice; prove (or convince yourself) it leads to global optimum. Often sort first.*

- [ ] ⭐ Jump Game — LC 55 · M
- [ ] ⭐ Jump Game II — LC 45 · M
- [ ] ⭐ Gas Station — LC 134 · M
- [ ] ⭐ Candy — LC 135 · H
- [ ] ⭐ Partition Labels — LC 763 · M
- [ ] ⭐ Hand of Straights — LC 846 · M
- [ ] ⭐ Merge Triplets to Form Target Triplet — LC 1899 · M
- [ ] ⭐ Valid Parenthesis String — LC 678 · M
- [ ] ⭐ Task Scheduler — LC 621 · M
- [ ] ⭐ Queue Reconstruction by Height — LC 406 · M
- [ ] Assign Cookies — LC 455 · E
- [ ] Lemonade Change — LC 860 · E
- [ ] Best Time to Buy and Sell Stock II — LC 122 · M
- [ ] Boats to Save People — LC 881 · M
- [ ] Two City Scheduling — LC 1029 · M
- [ ] Bag of Tokens — LC 948 · M
- [ ] Advantage Shuffle — LC 870 · M
- [ ] Wiggle Subsequence — LC 376 · M
- [ ] Remove K Digits — LC 402 · M
- [ ] Minimum Number of Arrows to Burst Balloons — LC 452 · M
- [ ] Non-overlapping Intervals — LC 435 · M
- [ ] Broken Calculator — LC 991 · M
- [ ] Maximum Units on a Truck — LC 1710 · E
- [ ] Minimum Platforms / Job Sequencing / Fractional Knapsack — GFG · M
- [ ] N Meetings in One Room — GFG · M
- [ ] Reorganize String — LC 767 · M
- [ ] Minimum Number of Increments on Subarrays to Form a Target Array — LC 1526 · H
- [ ] Course Schedule III — LC 630 · H
- [ ] Create Maximum Number — LC 321 · H

## 29. Intervals
- [ ] ⭐ Insert Interval — LC 57 · M
- [ ] ⭐ Merge Intervals — LC 56 · M
- [ ] ⭐ Non-overlapping Intervals — LC 435 · M
- [ ] ⭐ Meeting Rooms 🔒 — LC 252 · E
- [ ] ⭐ Meeting Rooms II 🔒 — LC 253 · M
- [ ] ⭐ Minimum Number of Arrows to Burst Balloons — LC 452 · M
- [ ] Interval List Intersections — LC 986 · M
- [ ] Employee Free Time 🔒 — LC 759 · H
- [ ] My Calendar I / II / III — LC 729 / 731 / 732 · M
- [ ] Remove Covered Intervals — LC 1288 · M
- [ ] Car Pooling — LC 1094 · M
- [ ] Meeting Rooms III — LC 2402 · H
- [ ] Data Stream as Disjoint Intervals — LC 352 · H
- [ ] Minimum Interval to Include Each Query — LC 1851 · H
- [ ] Summary Ranges — LC 228 · E
- [ ] The Skyline Problem — LC 218 · H

## 30. Tries
- [ ] ⭐ Implement Trie (Prefix Tree) — LC 208 · M
- [ ] ⭐ Design Add and Search Words Data Structure — LC 211 · M
- [ ] ⭐ Word Search II — LC 212 · H
- [ ] ⭐ Search Suggestions System — LC 1268 · M
- [ ] Replace Words — LC 648 · M
- [ ] Longest Word in Dictionary — LC 720 · M
- [ ] Map Sum Pairs — LC 677 · M
- [ ] Maximum XOR of Two Numbers in an Array — LC 421 · M
- [ ] Prefix and Suffix Search — LC 745 · H
- [ ] Stream of Characters — LC 1032 · H
- [ ] Palindrome Pairs — LC 336 · H
- [ ] Concatenated Words — LC 472 · H
- [ ] Word Squares 🔒 — LC 425 · H
- [ ] Design Search Autocomplete System 🔒 — LC 642 · H

## 31. Bit Manipulation
*Learn: AND, OR, XOR, shifts, `n & (n-1)`, `n & -n`, checking/setting/clearing the i-th bit.*

- [ ] ⭐ Single Number — LC 136 · E
- [ ] ⭐ Number of 1 Bits — LC 191 · E
- [ ] ⭐ Counting Bits — LC 338 · E
- [ ] ⭐ Reverse Bits — LC 190 · E
- [ ] ⭐ Missing Number — LC 268 · E
- [ ] ⭐ Sum of Two Integers — LC 371 · M
- [ ] ⭐ Reverse Integer — LC 7 · M
- [ ] Single Number II — LC 137 · M
- [ ] Single Number III — LC 260 · M
- [ ] Power of Two — LC 231 · E
- [ ] Power of Four — LC 342 · E
- [ ] Bitwise AND of Numbers Range — LC 201 · M
- [ ] Divide Two Integers — LC 29 · M
- [ ] Hamming Distance / Total Hamming Distance — LC 461 / 477 · E/M
- [ ] Find the Difference — LC 389 · E
- [ ] Minimum Flips to Make a OR b Equal to c — LC 1318 · M
- [ ] Maximum XOR of Two Numbers in an Array — LC 421 · M
- [ ] Subsets using Bitmask — LC 78 · M
- [ ] Gray Code — LC 89 · M
- [ ] Maximum Product of Word Lengths — LC 318 · M
- [ ] Count Triplets That Can Form Two Arrays of Equal XOR — LC 1442 · M
- [ ] XOR Queries of a Subarray — LC 1310 · M
- [ ] UTF-8 Validation — LC 393 · M

## 32. Math, Number Theory & Matrix
- [ ] ⭐ Rotate Image — LC 48 · M
- [ ] ⭐ Spiral Matrix — LC 54 · M
- [ ] ⭐ Set Matrix Zeroes — LC 73 · M
- [ ] ⭐ Happy Number — LC 202 · E
- [ ] ⭐ Plus One — LC 66 · E
- [ ] ⭐ Pow(x, n) — LC 50 · M
- [ ] ⭐ Multiply Strings — LC 43 · M
- [ ] ⭐ Detect Squares — LC 2013 · M
- [ ] Spiral Matrix II — LC 59 · M
- [ ] Game of Life — LC 289 · M
- [ ] Count Primes (Sieve of Eratosthenes) — LC 204 · M
- [ ] Palindrome Number — LC 9 · E
- [ ] Roman to Integer / Integer to Roman — LC 13 / 12 · E/M
- [ ] Excel Sheet Column Number / Title — LC 171 / 168 · E
- [ ] Add Binary — LC 67 · E
- [ ] Fizz Buzz — LC 412 · E
- [ ] Max Points on a Line — LC 149 · H
- [ ] Sqrt(x) — LC 69 · E
- [ ] GCD / LCM / Modular Exponentiation / nCr mod p — Concept · M
- [ ] Fraction to Recurring Decimal — LC 166 · M
- [ ] Angle Between Hands of a Clock — LC 1344 · M
- [ ] Random Pick with Weight — LC 528 · M
- [ ] Rectangle Area — LC 223 · M
- [ ] Reservoir Sampling (Linked List Random Node) — LC 382 · M
- [ ] Valid Number — LC 65 · H
- [ ] Diagonal Traverse — LC 498 · M
- [ ] Ugly Number — LC 263 · E
- [ ] Factorial Trailing Zeroes — LC 172 · M

## 33. Advanced String Algorithms
- [ ] ⭐ Longest Common Prefix — LC 14 · E
- [ ] ⭐ Reverse Words in a String — LC 151 · M
- [ ] ⭐ Implement strStr() (learn **KMP**) — LC 28 · E
- [ ] ⭐ String to Integer (atoi) — LC 8 · M
- [ ] ⭐ Zigzag Conversion — LC 6 · M
- [ ] Count and Say — LC 38 · M
- [ ] Shortest Palindrome (KMP) — LC 214 · H
- [ ] Longest Happy Prefix (KMP) — LC 1392 · H
- [ ] Repeated String Match (Rabin-Karp) — LC 686 · M
- [ ] Repeated Substring Pattern — LC 459 · E
- [ ] Longest Palindromic Substring (Manacher's) — LC 5 · M
- [ ] Text Justification — LC 68 · H
- [ ] Minimum Add to Make Parentheses Valid — LC 921 · M
- [ ] Find the Index of the First Occurrence in a String — LC 28 · E
- [ ] Sum of Scores of Built Strings (Z-algorithm) — LC 2223 · H
- [ ] Distinct Echo Substrings (rolling hash) — LC 1316 · H
- [ ] Longest Duplicate Substring (binary search + rolling hash) — LC 1044 · H
- [ ] Rearrange Spaces Between Words — LC 1592 · E
- [ ] Compare Version Numbers — LC 165 · M
- [ ] Custom Sort String — LC 791 · M

---

# PART 7 — Design & Advanced

## 34. Data Structure Design
- [ ] ⭐ LRU Cache — LC 146 · M
- [ ] ⭐ LFU Cache — LC 460 · H
- [ ] ⭐ Min Stack — LC 155 · M
- [ ] ⭐ Insert Delete GetRandom O(1) — LC 380 · M
- [ ] ⭐ Time Based Key-Value Store — LC 981 · M
- [ ] ⭐ Design Twitter — LC 355 · M
- [ ] ⭐ Implement Trie — LC 208 · M
- [ ] ⭐ Find Median from Data Stream — LC 295 · H
- [ ] ⭐ Serialize and Deserialize Binary Tree — LC 297 · H
- [ ] Design HashMap / HashSet — LC 706 / 705 · E
- [ ] Implement Queue using Stacks — LC 232 · E
- [ ] Design Browser History — LC 1472 · M
- [ ] Design Underground System — LC 1396 · M
- [ ] Design Hit Counter 🔒 — LC 362 · M
- [ ] Snapshot Array — LC 1146 · M
- [ ] Design Circular Queue / Deque — LC 622 / 641 · M
- [ ] Peeking Iterator — LC 284 · M
- [ ] Flatten Nested List Iterator — LC 341 · M
- [ ] Design Tic-Tac-Toe 🔒 — LC 348 · M
- [ ] All O`one Data Structure — LC 432 · H
- [ ] Insert Delete GetRandom O(1) – Duplicates Allowed — LC 381 · H
- [ ] Design Skiplist — LC 1206 · H
- [ ] Max Stack 🔒 — LC 716 · H
- [ ] Design File System 🔒 — LC 1166 · M
- [ ] Logger Rate Limiter 🔒 — LC 359 · E
- [ ] Design Excel Sum Formula 🔒 — LC 631 · H

## 35. Advanced Data Structures (Optional but valuable for top-tier interviews)
*Not needed for 90% of interviews. Learn after finishing everything above.*

**Segment Tree / Fenwick Tree (BIT)**
- [ ] Range Sum Query – Mutable — LC 307 · M
- [ ] Count of Smaller Numbers After Self — LC 315 · H
- [ ] Count of Range Sum — LC 327 · H
- [ ] Reverse Pairs — LC 493 · H
- [ ] The Skyline Problem — LC 218 · H
- [ ] My Calendar III — LC 732 · H
- [ ] Range Sum Query 2D – Mutable 🔒 — LC 308 · H
- [ ] Longest Increasing Subsequence II — LC 2407 · H

**Sparse Table / Monotonic Deque / Sqrt Decomposition**
- [ ] Range Minimum Query (Sparse Table) — Concept · M
- [ ] Sliding Window Maximum (Deque) — LC 239 · H

**Other**
- [ ] Sorting Algorithm implementations (Heap Sort, Radix, Counting) — Concept · M
- [ ] Lowest Common Ancestor using Binary Lifting — Concept · H
- [ ] Euler Tour + Subtree queries — Concept · H
- [ ] Bloom Filter / Consistent Hashing (design discussions) — Concept · M
- [ ] AVL / Red-Black Tree (conceptual understanding) — Concept · M
- [ ] Skip List, B-Tree (conceptual) — Concept · M

---

# ✅ After You Finish This Sheet

1. **Mock interviews** (Pramp, interviewing.io, or with a friend). Explaining your thought process out loud is a separate skill from solving.
2. **Timed practice:** pick 2 random Mediums in 45 minutes, weekly.
3. **LeetCode contests:** 1–2 per month for speed and exposure to new problem styles.
4. **Company-tagged questions** only for the specific company you're interviewing at (last 6 months tag).
5. **Beyond DSA:** basics of OOP, System Design (start with Low-Level Design, then High-Level Design), DBMS, OS, Computer Networks, and behavioural (STAR format) questions.
6. **Revise your notebook** the week before the interview. Don't learn new topics in the last 3 days.

---

### 📈 Progress Tracker

| Section | ⭐ Core Done | Total Done |
|---|---|---|
| Arrays & Hashing | /19 | /35 |
| Two Pointers | /6 | /14 |
| Sliding Window | /9 | /20 |
| Prefix Sum | /5 | /10 |
| Binary Search | /11 | /27 |
| Stack & Monotonic Stack | /14 | /32 |
| Linked List | /15 | /30 |
| Backtracking | /15 | /27 |
| Trees & BST | /33 | /73 |
| Heap | /11 | /30 |
| Graphs (all) | /45 | /90 |
| DP (all) | /55 | /140 |
| Greedy / Intervals / Trie / Bits / Math / Strings / Design | /70 | /180 |

> **Final tip:** Consistency beats intensity. 2 problems a day for 6 months is far better than 20 problems a day for 2 weeks. Good luck! 🚀
