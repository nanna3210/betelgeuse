---
notion_page_id: 3f5db6aa-17a8-8173-9751-ef0cc1f1efd7
---
# 🚀 Array DSA Mastery Roadmap (Beginner → Advanced)

**How to use this file**
1. Go **phase by phase, top to bottom**. Don't skip ahead.
2. For each problem: try **20–30 min** yourself → then read hints/editorial → then **re-solve it from scratch the next day**.
3. Write the **pattern name** in your notebook after solving. Patterns matter more than problems.
4. After every phase, redo 5 random problems from that phase without looking.
5. Track with the checkboxes `[ ]` → `[x]`.

**Legend:** 🟢 Easy | 🟡 Medium | 🔴 Hard
**LC** = LeetCode number | **GFG** = GeeksforGeeks | **CF** = Codeforces | **CSES** = CSES Problem Set | **CN** = Coding Ninjas

> Total: ~330 problems. Realistic time: 3–5 months at 2–3 problems/day.

---

## 📑 Pattern Index (what you will master)

| # | Pattern | Phase |
|---|---------|-------|
| 1 | Traversal / Simulation | 1 |
| 2 | In-place Modification | 2 |
| 3 | Prefix Sum / Suffix / Difference Array | 3 |
| 4 | Hashing (Frequency / Complement) | 4 |
| 5 | Two Pointers | 5 |
| 6 | Sliding Window (Fixed & Variable) | 6 |
| 7 | Sorting + Greedy | 7 |
| 8 | Intervals | 8 |
| 9 | Kadane / Subarray DP | 9 |
| 10 | Prefix Sum + HashMap | 10 |
| 11 | Index as Hash / Cyclic Sort | 11 |
| 12 | Binary Search on Array / on Answer | 12 |
| 13 | Matrix / 2D Array | 13 |
| 14 | Monotonic Stack / Deque | 14 |
| 15 | Heap / Top-K | 15 |
| 16 | Bit Manipulation on Arrays | 16 |
| 17 | Permutation / Math tricks | 17 |
| 18 | Backtracking on Arrays | 18 |
| 19 | DP on Arrays | 19 |
| 20 | Range Query Structures (BIT, Segment Tree, Sparse Table) | 20 |
| 21 | Advanced / Mixed Interview Hards | 21 |

---

# PHASE 0 — Warm-up (Absolute Basics)
**Goal:** get comfortable with loops, indexing, and edge cases. Pattern: **Traversal**

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 1 | Print array elements | Traversal | 🟢 | GFG |
| [ ] | 2 | Sum of all elements | Traversal | 🟢 | GFG |
| [ ] | 3 | Find largest element | Traversal / Max | 🟢 | GFG |
| [ ] | 4 | Find smallest element | Traversal / Min | 🟢 | GFG |
| [ ] | 5 | Find second largest element | Track 2 values | 🟢 | GFG |
| [ ] | 6 | Find second smallest element | Track 2 values | 🟢 | GFG |
| [ ] | 7 | Find third largest element | Track 3 values | 🟢 | GFG |
| [ ] | 8 | Count even and odd elements | Counting | 🟢 | GFG |
| [ ] | 9 | Linear search | Traversal | 🟢 | GFG |
| [ ] | 10 | Check if array is sorted (LC 1752 variant: Check if Array Is Sorted and Rotated) | Compare adjacent | 🟢 | LC 1752 |
| [ ] | 11 | Reverse an array | Two pointers (swap) | 🟢 | GFG |
| [ ] | 12 | Find average of array | Traversal | 🟢 | GFG |
| [ ] | 13 | Count frequency of each element | Counting | 🟢 | GFG |
| [ ] | 14 | Find index of max and min element | Traversal | 🟢 | GFG |
| [ ] | 15 | Copy array into another array | Traversal | 🟢 | GFG |
| [ ] | 16 | Count elements greater than X | Traversal | 🟢 | GFG |
| [ ] | 17 | Left rotate array by 1 | Shift | 🟢 | GFG |
| [ ] | 18 | Right rotate array by 1 | Shift | 🟢 | GFG |
| [ ] | 19 | Max difference between adjacent elements | Compare adjacent | 🟢 | GFG |
| [ ] | 20 | Print alternate elements | Index stepping | 🟢 | GFG |

---

# PHASE 1 — Simulation & Easy Array Problems
**Pattern:** Traversal, Simulation, Basic Counting

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 21 | Running Sum of 1d Array | Prefix sum (intro) | 🟢 | LC 1480 |
| [ ] | 22 | Build Array from Permutation | Index mapping | 🟢 | LC 1920 |
| [ ] | 23 | Concatenation of Array | Simulation | 🟢 | LC 1929 |
| [ ] | 24 | Shuffle the Array | Simulation | 🟢 | LC 1470 |
| [ ] | 25 | Richest Customer Wealth | Traversal | 🟢 | LC 1672 |
| [ ] | 26 | Number of Good Pairs | Counting | 🟢 | LC 1512 |
| [ ] | 27 | How Many Numbers Are Smaller Than the Current Number | Counting | 🟢 | LC 1365 |
| [ ] | 28 | Decompress Run-Length Encoded List | Simulation | 🟢 | LC 1313 |
| [ ] | 29 | Create Target Array in the Given Order | Simulation | 🟢 | LC 1389 |
| [ ] | 30 | Kids With the Greatest Number of Candies | Max + compare | 🟢 | LC 1431 |
| [ ] | 31 | Find Numbers with Even Number of Digits | Traversal | 🟢 | LC 1295 |
| [ ] | 32 | Max Consecutive Ones | Counting streak | 🟢 | LC 485 |
| [ ] | 33 | Height Checker | Sort & compare | 🟢 | LC 1051 |
| [ ] | 34 | Maximum Product Difference Between Two Pairs | Max/min tracking | 🟢 | LC 1913 |
| [ ] | 35 | Minimum Number Game | Simulation | 🟢 | LC 2974 |
| [ ] | 36 | Final Value of Variable After Operations | Simulation | 🟢 | LC 2011 |
| [ ] | 37 | Sum of Unique Elements | Counting | 🟢 | LC 1748 |
| [ ] | 38 | Maximum Population Year | Difference array (intro) | 🟢 | LC 1854 |
| [ ] | 39 | Special Array With X Elements >= X | Counting / sorting | 🟢 | LC 1608 |
| [ ] | 40 | Count Elements With Strictly Smaller and Greater Elements | Min/Max | 🟢 | LC 2148 |
| [ ] | 41 | Find the Highest Altitude | Prefix sum | 🟢 | LC 1732 |
| [ ] | 42 | Sort Array By Parity | Partition | 🟢 | LC 905 |
| [ ] | 43 | Sort Array By Parity II | Two-index placement | 🟢 | LC 922 |
| [ ] | 44 | Monotonic Array | Compare adjacent | 🟢 | LC 896 |
| [ ] | 45 | Valid Mountain Array | Traversal / two pointers | 🟢 | LC 941 |
| [ ] | 46 | Third Maximum Number | Track top 3 | 🟢 | LC 414 |
| [ ] | 47 | Maximum Subarray (just try brute force first) | Brute force | 🟢 | LC 53 |
| [ ] | 48 | Best Time to Buy and Sell Stock | Track min so far | 🟢 | LC 121 |
| [ ] | 49 | Best Time to Buy and Sell Stock II | Greedy | 🟡 | LC 122 |
| [ ] | 50 | Plus One | Carry simulation | 🟢 | LC 66 |

---

# PHASE 2 — In-place Modification Pattern
**Pattern:** Read pointer / Write pointer, Swapping, Partitioning

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 51 | Move Zeroes | Write pointer | 🟢 | LC 283 |
| [ ] | 52 | Remove Element | Write pointer | 🟢 | LC 27 |
| [ ] | 53 | Remove Duplicates from Sorted Array | Write pointer | 🟢 | LC 26 |
| [ ] | 54 | Remove Duplicates from Sorted Array II | Write pointer (k=2) | 🟡 | LC 80 |
| [ ] | 55 | Rotate Array (3 methods: extra array, reverse, cycle) | Reversal | 🟡 | LC 189 |
| [ ] | 56 | Check if Array Is Sorted and Rotated | Count breakpoints | 🟢 | LC 1752 |
| [ ] | 57 | Merge Sorted Array | Two pointers from end | 🟢 | LC 88 |
| [ ] | 58 | Sort Colors (Dutch National Flag) | 3-way partition | 🟡 | LC 75 |
| [ ] | 59 | Reverse String (as array) | Two pointers | 🟢 | LC 344 |
| [ ] | 60 | Squares of a Sorted Array | Two pointers from ends | 🟢 | LC 977 |
| [ ] | 61 | Replace Elements with Greatest Element on Right Side | Right-to-left scan | 🟢 | LC 1299 |
| [ ] | 62 | Duplicate Zeros | In-place shifting | 🟡 | LC 1089 |
| [ ] | 63 | Rearrange Array Elements by Sign | Two-index placement | 🟡 | LC 2149 |
| [ ] | 64 | Wiggle Sort | Swap adjacent | 🟡 | LC 280 |
| [ ] | 65 | Wiggle Sort II | Sort + interleave / quickselect | 🟡 | LC 324 |
| [ ] | 66 | Move All Negative Elements to One Side | Partition | 🟢 | GFG |
| [ ] | 67 | Segregate 0s and 1s | Partition | 🟢 | GFG |
| [ ] | 68 | Rearrange array alternating positive & negative (keep order) | Rotation / extra space | 🟡 | GFG |
| [ ] | 69 | Rotate Array by D elements (Juggling Algorithm) | GCD cycles | 🟡 | GFG |
| [ ] | 70 | Block Swap Algorithm for array rotation | Swapping blocks | 🟡 | GFG |
| [ ] | 71 | Reverse array in groups of size K | Group reversal | 🟢 | GFG |
| [ ] | 72 | Find Original Array From Doubled Array | Sort + freq | 🟡 | LC 2007 |
| [ ] | 73 | Pancake Sorting | Reverse prefix | 🟡 | LC 969 |
| [ ] | 74 | Minimum Swaps to Sort Array | Cycle detection | 🟡 | GFG |
| [ ] | 75 | Array Partition (Maximize pair sum) | Sort + greedy | 🟢 | LC 561 |

---

# PHASE 3 — Prefix Sum, Suffix Sum & Difference Array
**Pattern:** Precompute to answer range queries in O(1)

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 76 | Range Sum Query – Immutable | Prefix sum | 🟢 | LC 303 |
| [ ] | 77 | Find Pivot Index | Prefix sum | 🟢 | LC 724 |
| [ ] | 78 | Find the Middle Index in Array | Prefix sum | 🟢 | LC 1991 |
| [ ] | 79 | Product of Array Except Self | Prefix + Suffix product | 🟡 | LC 238 |
| [ ] | 80 | Left and Right Sum Differences | Prefix / Suffix | 🟢 | LC 2574 |
| [ ] | 81 | Subarray Sum Equals K | Prefix + HashMap | 🟡 | LC 560 |
| [ ] | 82 | Corporate Flight Bookings | Difference array | 🟡 | LC 1109 |
| [ ] | 83 | Car Pooling | Difference array | 🟡 | LC 1094 |
| [ ] | 84 | Range Addition | Difference array | 🟡 | LC 370 |
| [ ] | 85 | Maximum Population Year | Difference array | 🟢 | LC 1854 |
| [ ] | 86 | Minimum Value to Get Positive Step by Step Sum | Prefix min | 🟢 | LC 1413 |
| [ ] | 87 | Maximum Score After Splitting a String (array view) | Prefix / suffix | 🟢 | LC 1422 |
| [ ] | 88 | Maximum Points You Can Obtain from Cards | Prefix + suffix | 🟡 | LC 1423 |
| [ ] | 89 | Best Sightseeing Pair | Prefix max | 🟡 | LC 1014 |
| [ ] | 90 | Trapping Rain Water | Prefix max + suffix max | 🔴 | LC 42 |
| [ ] | 91 | Count Number of Teams (prefix counting) | Prefix counting | 🟡 | LC 1395 |
| [ ] | 92 | Equilibrium Point | Prefix sum | 🟢 | GFG |
| [ ] | 93 | Maximum Sum of 3 Non-Overlapping Subarrays | Prefix + DP | 🔴 | LC 689 |
| [ ] | 94 | Number of Ways to Split Array | Prefix sum | 🟡 | LC 2270 |
| [ ] | 95 | Ways to Make a Fair Array | Prefix / suffix parity | 🟡 | LC 1664 |
| [ ] | 96 | Sum of All Odd Length Subarrays | Prefix sum / contribution | 🟢 | LC 1588 |
| [ ] | 97 | Sum of Subarray Minimums | Contribution technique + stack | 🟡 | LC 907 |
| [ ] | 98 | Shifting Letters (array view) | Suffix sum | 🟡 | LC 848 |
| [ ] | 99 | Product of the Last K Numbers | Prefix product | 🟡 | LC 1352 |
| [ ] | 100 | Minimum Operations to Reduce X to Zero | Prefix + hash / window | 🟡 | LC 1658 |
| [ ] | 101 | Range Sum Query 2D – Immutable | 2D prefix sum | 🟡 | LC 304 |
| [ ] | 102 | Matrix Block Sum | 2D prefix sum | 🟡 | LC 1314 |

---

# PHASE 4 — Hashing on Arrays
**Pattern:** Frequency map, Complement lookup, Set for duplicates

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 103 | Two Sum | Complement hashing | 🟢 | LC 1 |
| [ ] | 104 | Contains Duplicate | HashSet | 🟢 | LC 217 |
| [ ] | 105 | Contains Duplicate II | HashMap (index) | 🟢 | LC 219 |
| [ ] | 106 | Contains Duplicate III | Bucket / TreeSet | 🔴 | LC 220 |
| [ ] | 107 | Single Number | XOR / HashMap | 🟢 | LC 136 |
| [ ] | 108 | Majority Element (Boyer-Moore) | Voting algorithm | 🟢 | LC 169 |
| [ ] | 109 | Majority Element II | Extended Boyer-Moore | 🟡 | LC 229 |
| [ ] | 110 | Intersection of Two Arrays | HashSet | 🟢 | LC 349 |
| [ ] | 111 | Intersection of Two Arrays II | HashMap freq | 🟢 | LC 350 |
| [ ] | 112 | Union of Two Arrays | HashSet | 🟢 | GFG |
| [ ] | 113 | Find the Difference of Two Arrays | HashSet | 🟢 | LC 2215 |
| [ ] | 114 | Longest Consecutive Sequence | HashSet, start of sequence | 🟡 | LC 128 |
| [ ] | 115 | Degree of an Array | HashMap (first/last/count) | 🟢 | LC 697 |
| [ ] | 116 | Find All Duplicates in an Array | HashSet / index trick | 🟡 | LC 442 |
| [ ] | 117 | Find All Numbers Disappeared in an Array | HashSet / index trick | 🟢 | LC 448 |
| [ ] | 118 | Set Mismatch | Freq / math | 🟢 | LC 645 |
| [ ] | 119 | Unique Number of Occurrences | HashMap + HashSet | 🟢 | LC 1207 |
| [ ] | 120 | Find Lucky Integer in an Array | Freq | 🟢 | LC 1394 |
| [ ] | 121 | Top K Frequent Elements | Freq + bucket / heap | 🟡 | LC 347 |
| [ ] | 122 | Sort Array by Increasing Frequency | Freq + custom sort | 🟢 | LC 1636 |
| [ ] | 123 | Check If N and Its Double Exist | HashSet | 🟢 | LC 1346 |
| [ ] | 124 | Check if Array Pairs Are Divisible by k | Remainder freq | 🟡 | LC 1497 |
| [ ] | 125 | 4Sum II | HashMap of pair sums | 🟡 | LC 454 |
| [ ] | 126 | Two Sum II – Input Array Is Sorted | Two pointers | 🟡 | LC 167 |
| [ ] | 127 | Number of Pairs of Strings/Elements with Given Sum (count pairs with sum K) | Complement counting | 🟢 | GFG |
| [ ] | 128 | Maximum Number of Pairs in Array | Freq | 🟢 | LC 2341 |
| [ ] | 129 | Distribute Candies | HashSet | 🟢 | LC 575 |
| [ ] | 130 | Longest Harmonious Subsequence | Freq neighbors | 🟢 | LC 594 |
| [ ] | 131 | Maximum Sum with Distinct Pair Digit-Sum (Max Sum of a Pair With Equal Sum of Digits) | HashMap | 🟡 | LC 2342 |
| [ ] | 132 | Count Number of Bad Pairs | Hash on (i - nums[i]) | 🟡 | LC 2364 |
| [ ] | 133 | Find Missing and Repeating | Math / Hash | 🟢 | GFG |
| [ ] | 134 | Longest Subarray with Sum K (positives & negatives) | Prefix + hash | 🟡 | GFG |
| [ ] | 135 | Count Distinct Elements in Every Window | Freq map | 🟡 | GFG |
| [ ] | 136 | Winner of an Election / Most Frequent | Freq | 🟢 | GFG |
| [ ] | 137 | First Repeating Element | HashMap | 🟢 | GFG |
| [ ] | 138 | First Non-Repeating Element in Array | Freq | 🟢 | GFG |
| [ ] | 139 | Subarray with 0 Sum (exists?) | Prefix + HashSet | 🟡 | GFG |
| [ ] | 140 | Find Triplets with Zero Sum (existence) | Hash / Two pointers | 🟡 | GFG |
| [ ] | 141 | Pairs with Difference K | HashSet | 🟢 | GFG |
| [ ] | 142 | Array Subset of Another Array | HashMap | 🟢 | GFG |
| [ ] | 143 | Find All Pairs with Given Sum | Hash | 🟢 | GFG |
| [ ] | 144 | Longest Subarray with Equal 0s and 1s (Contiguous Array) | Prefix + hash (map 0→-1) | 🟡 | LC 525 |
| [ ] | 145 | Minimum Index Sum / Common Elements in Three Sorted Arrays | Hash / pointers | 🟢 | LC 1213 |

---

# PHASE 5 — Two Pointers
**Pattern:** Opposite ends, Same direction (fast/slow), Sorted-array search

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 146 | Two Sum II | Opposite ends | 🟡 | LC 167 |
| [ ] | 147 | 3Sum | Sort + two pointers | 🟡 | LC 15 |
| [ ] | 148 | 3Sum Closest | Sort + two pointers | 🟡 | LC 16 |
| [ ] | 149 | 3Sum Smaller | Sort + two pointers | 🟡 | LC 259 |
| [ ] | 150 | 4Sum | Sort + 2 loops + two pointers | 🟡 | LC 18 |
| [ ] | 151 | Valid Triangle Number | Sort + two pointers | 🟡 | LC 611 |
| [ ] | 152 | Container With Most Water | Greedy two pointers | 🟡 | LC 11 |
| [ ] | 153 | Trapping Rain Water (two-pointer solution) | Two pointers | 🔴 | LC 42 |
| [ ] | 154 | Sort Colors | Three pointers | 🟡 | LC 75 |
| [ ] | 155 | Boats to Save People | Sort + two pointers | 🟡 | LC 881 |
| [ ] | 156 | Number of Subsequences That Satisfy the Given Sum Condition | Sort + two pointers + pow | 🟡 | LC 1498 |
| [ ] | 157 | Minimum Size Subarray Sum | Same-direction | 🟡 | LC 209 |
| [ ] | 158 | Find the Duplicate Number | Fast/slow (Floyd) | 🟡 | LC 287 |
| [ ] | 159 | Merge Intervals via Two Pointers (Interval List Intersections) | Two pointers on arrays | 🟡 | LC 986 |
| [ ] | 160 | Intersection of Two Sorted Arrays | Two pointers | 🟢 | GFG |
| [ ] | 161 | Union of Two Sorted Arrays | Two pointers | 🟢 | GFG |
| [ ] | 162 | Median of Two Sorted Arrays (merge approach first) | Two pointers → Binary search | 🔴 | LC 4 |
| [ ] | 163 | Remove Duplicates (all variants) | Slow/fast | 🟢 | LC 26/80 |
| [ ] | 164 | Is Subsequence | Two pointers | 🟢 | LC 392 |
| [ ] | 165 | Shortest Unsorted Continuous Subarray | Two pointers / stack | 🟡 | LC 581 |
| [ ] | 166 | Minimum Absolute Difference | Sort + adjacent | 🟢 | LC 1200 |
| [ ] | 167 | Pair with Given Difference | Sort + two pointers | 🟢 | GFG |
| [ ] | 168 | Closest Pair to Given Sum in Two Sorted Arrays | Two pointers | 🟡 | GFG |
| [ ] | 169 | Find K Closest Elements | Two pointers / BS | 🟡 | LC 658 |
| [ ] | 170 | Sort Transformed Array | Two pointers (parabola) | 🟡 | LC 360 |
| [ ] | 171 | Max Number of K-Sum Pairs | Sort + two pointers / hash | 🟡 | LC 1679 |
| [ ] | 172 | Minimize Maximum Pair Sum in Array | Sort + two pointers | 🟡 | LC 1877 |
| [ ] | 173 | Rotate Array – Two Pointer / Reversal | Reversal | 🟡 | LC 189 |
| [ ] | 174 | Two Sum Less Than K | Sort + two pointers | 🟢 | LC 1099 |
| [ ] | 175 | Count Pairs Whose Sum is Less than Target | Sort + two pointers | 🟢 | LC 2824 |

---

# PHASE 6 — Sliding Window
**Pattern:** Fixed window, Variable window (expand/shrink), Window + hashmap, "At most K" trick

### 6A — Fixed-Size Window
| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 176 | Maximum Sum Subarray of Size K | Fixed window | 🟢 | GFG |
| [ ] | 177 | Maximum Average Subarray I | Fixed window | 🟢 | LC 643 |
| [ ] | 178 | First Negative Number in Every Window of Size K | Fixed window + queue | 🟡 | GFG |
| [ ] | 179 | Count Occurrences of Anagrams (array/string) | Fixed window + freq | 🟡 | GFG |
| [ ] | 180 | Sliding Window Maximum | Fixed window + deque | 🔴 | LC 239 |
| [ ] | 181 | Sliding Window Median | Two heaps / multiset | 🔴 | LC 480 |
| [ ] | 182 | Number of Sub-arrays of Size K and Average ≥ Threshold | Fixed window | 🟡 | LC 1343 |
| [ ] | 183 | Maximum Points You Can Obtain from Cards | Fixed window (complement) | 🟡 | LC 1423 |
| [ ] | 184 | Defuse the Bomb | Circular fixed window | 🟢 | LC 1652 |
| [ ] | 185 | Grumpy Bookstore Owner | Fixed window | 🟡 | LC 1052 |
| [ ] | 186 | Maximum Sum of Distinct Subarrays With Length K | Fixed window + set | 🟡 | LC 2461 |
| [ ] | 187 | Minimum Swaps to Group All 1's Together | Fixed window | 🟡 | LC 1151 |
| [ ] | 188 | Minimum Swaps to Group All 1's Together II (circular) | Circular window | 🟡 | LC 2134 |
| [ ] | 189 | Find All Anagrams in a String | Fixed window | 🟡 | LC 438 |
| [ ] | 190 | Permutation in String | Fixed window | 🟡 | LC 567 |
| [ ] | 191 | Substring with Concatenation of All Words | Fixed window + hash | 🔴 | LC 30 |
| [ ] | 192 | Diet Plan Performance | Fixed window | 🟢 | LC 1176 |

### 6B — Variable-Size Window
| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 193 | Minimum Size Subarray Sum | Shrinkable window | 🟡 | LC 209 |
| [ ] | 194 | Longest Subarray with Sum ≤ K (positives) | Variable window | 🟡 | GFG |
| [ ] | 195 | Longest Substring Without Repeating Characters | Window + set/map | 🟡 | LC 3 |
| [ ] | 196 | Longest Substring with At Most K Distinct Characters | Window + map | 🟡 | LC 340 |
| [ ] | 197 | Fruit Into Baskets | At most 2 distinct | 🟡 | LC 904 |
| [ ] | 198 | Max Consecutive Ones III | Window with ≤K zeros | 🟡 | LC 1004 |
| [ ] | 199 | Longest Subarray of 1's After Deleting One Element | Window ≤1 zero | 🟡 | LC 1493 |
| [ ] | 200 | Longest Repeating Character Replacement | Window + maxfreq | 🟡 | LC 424 |
| [ ] | 201 | Minimum Window Substring | Window + need/have | 🔴 | LC 76 |
| [ ] | 202 | Subarray Product Less Than K | Window (product) | 🟡 | LC 713 |
| [ ] | 203 | Binary Subarrays With Sum | Atmost(K) – Atmost(K-1) | 🟡 | LC 930 |
| [ ] | 204 | Count Number of Nice Subarrays | Atmost trick | 🟡 | LC 1248 |
| [ ] | 205 | Subarrays with K Different Integers | Atmost trick | 🔴 | LC 992 |
| [ ] | 206 | Longest Continuous Subarray With Absolute Diff ≤ Limit | Window + 2 deques | 🟡 | LC 1438 |
| [ ] | 207 | Maximum Erasure Value | Window + set | 🟡 | LC 1695 |
| [ ] | 208 | Get Equal Substrings Within Budget | Window | 🟡 | LC 1208 |
| [ ] | 209 | Frequency of the Most Frequent Element | Sort + window | 🟡 | LC 1838 |
| [ ] | 210 | Longest Nice Subarray | Window + bitmask | 🟡 | LC 2401 |
| [ ] | 211 | Minimum Operations to Reduce X to Zero | Window (find longest middle) | 🟡 | LC 1658 |
| [ ] | 212 | Count Subarrays With Fixed Bounds | Window / last positions | 🔴 | LC 2444 |
| [ ] | 213 | Length of Longest Subarray With at Most K Frequency | Window + freq | 🟡 | LC 2958 |
| [ ] | 214 | Maximum Sum of Subarray with Length in [L,R] | Window + prefix | 🔴 | GFG |
| [ ] | 215 | Shortest Subarray with Sum at Least K (negatives allowed) | Prefix + monotonic deque | 🔴 | LC 862 |
| [ ] | 216 | Longest Turbulent Subarray | Window / DP | 🟡 | LC 978 |
| [ ] | 217 | Minimum Window Subsequence | Window / DP | 🔴 | LC 727 |
| [ ] | 218 | Replace the Substring for Balanced String | Window | 🟡 | LC 1234 |
| [ ] | 219 | Count Subarrays Where Max Element Appears at Least K Times | Window | 🟡 | LC 2962 |
| [ ] | 220 | Take K of Each Character From Left and Right | Window complement | 🟡 | LC 2516 |

---

# PHASE 7 — Sorting + Greedy on Arrays
**Pattern:** Sort first, then decide greedily

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 221 | Assign Cookies | Sort + greedy | 🟢 | LC 455 |
| [ ] | 222 | Maximum Units on a Truck | Sort + greedy | 🟢 | LC 1710 |
| [ ] | 223 | Lemonade Change | Greedy simulation | 🟢 | LC 860 |
| [ ] | 224 | Jump Game | Greedy reach | 🟡 | LC 55 |
| [ ] | 225 | Jump Game II | Greedy BFS levels | 🟡 | LC 45 |
| [ ] | 226 | Jump Game III | BFS/DFS | 🟡 | LC 1306 |
| [ ] | 227 | Gas Station | Greedy | 🟡 | LC 134 |
| [ ] | 228 | Candy | Two-pass greedy | 🔴 | LC 135 |
| [ ] | 229 | Minimum Number of Arrows to Burst Balloons | Sort + greedy intervals | 🟡 | LC 452 |
| [ ] | 230 | Non-overlapping Intervals | Sort by end + greedy | 🟡 | LC 435 |
| [ ] | 231 | Queue Reconstruction by Height | Sort + insert | 🟡 | LC 406 |
| [ ] | 232 | Largest Number | Custom comparator | 🟡 | LC 179 |
| [ ] | 233 | Maximum Product of Three Numbers | Sort / top-3 | 🟢 | LC 628 |
| [ ] | 234 | Maximize Sum of Array After K Negations | Sort + greedy | 🟢 | LC 1005 |
| [ ] | 235 | Minimum Cost to Move Chips to Same Position | Parity | 🟢 | LC 1217 |
| [ ] | 236 | Minimum Moves to Equal Array Elements | Math / min | 🟢 | LC 453 |
| [ ] | 237 | Minimum Moves to Equal Array Elements II | Median | 🟡 | LC 462 |
| [ ] | 238 | Task Scheduler | Greedy + math | 🟡 | LC 621 |
| [ ] | 239 | Partition Labels | Greedy last-occurrence | 🟡 | LC 763 |
| [ ] | 240 | Hand of Straights | Sort + freq | 🟡 | LC 846 |
| [ ] | 241 | Divide Array in Sets of K Consecutive Numbers | Sort + freq | 🟡 | LC 1296 |
| [ ] | 242 | Maximum Length of Pair Chain | Sort by end | 🟡 | LC 646 |
| [ ] | 243 | Advantage Shuffle | Sort + greedy | 🟡 | LC 870 |
| [ ] | 244 | Minimum Platforms / Meeting Rooms II | Sort + sweep | 🟡 | LC 253 |
| [ ] | 245 | Maximum Sum Obtained of Any Permutation | Sort + difference array | 🟡 | LC 1589 |
| [ ] | 246 | Reduce Array Size to The Half | Freq + greedy | 🟡 | LC 1338 |
| [ ] | 247 | Minimum Difference Between Largest and Smallest Value in Three Moves | Sort + greedy | 🟡 | LC 1509 |
| [ ] | 248 | Minimum Difference Between Highest and Lowest of K Scores | Sort + window | 🟢 | LC 1984 |
| [ ] | 249 | Smallest Range II | Sort + greedy | 🟡 | LC 910 |
| [ ] | 250 | Max Chunks To Make Sorted | Greedy prefix max | 🟡 | LC 769 |
| [ ] | 251 | Max Chunks To Make Sorted II | Greedy / stack | 🔴 | LC 768 |
| [ ] | 252 | Merge Sort on Array (implement) | Divide & conquer | 🟡 | GFG |
| [ ] | 253 | Quick Sort / Quick Select (implement) | Partition | 🟡 | GFG |
| [ ] | 254 | Kth Largest Element in an Array | Quickselect / heap | 🟡 | LC 215 |
| [ ] | 255 | Count Inversions | Merge-sort counting | 🔴 | GFG |
| [ ] | 256 | Reverse Pairs | Merge-sort counting | 🔴 | LC 493 |
| [ ] | 257 | Count of Smaller Numbers After Self | Merge sort / BIT | 🔴 | LC 315 |
| [ ] | 258 | Sort an Array (merge/heap sort) | Sorting | 🟡 | LC 912 |
| [ ] | 259 | Counting Sort / Radix Sort (implement) | Non-comparison sort | 🟡 | GFG |
| [ ] | 260 | Relative Sort Array | Counting sort | 🟢 | LC 1122 |

---

# PHASE 8 — Intervals (Array of Pairs)
**Pattern:** Sort by start → merge/sweep

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 261 | Merge Intervals | Sort + merge | 🟡 | LC 56 |
| [ ] | 262 | Insert Interval | Linear merge | 🟡 | LC 57 |
| [ ] | 263 | Meeting Rooms | Sort + check overlap | 🟢 | LC 252 |
| [ ] | 264 | Meeting Rooms II | Sweep / heap | 🟡 | LC 253 |
| [ ] | 265 | Interval List Intersections | Two pointers | 🟡 | LC 986 |
| [ ] | 266 | Non-overlapping Intervals | Greedy | 🟡 | LC 435 |
| [ ] | 267 | Minimum Number of Arrows to Burst Balloons | Greedy | 🟡 | LC 452 |
| [ ] | 268 | Summary Ranges | Group consecutive | 🟢 | LC 228 |
| [ ] | 269 | Missing Ranges | Scan | 🟢 | LC 163 |
| [ ] | 270 | Employee Free Time | Merge intervals | 🔴 | LC 759 |
| [ ] | 271 | Remove Covered Intervals | Sort + greedy | 🟡 | LC 1288 |
| [ ] | 272 | My Calendar I | Intervals / BST | 🟡 | LC 729 |
| [ ] | 273 | Data Stream as Disjoint Intervals | Ordered map | 🔴 | LC 352 |
| [ ] | 274 | Video Stitching | Greedy intervals | 🟡 | LC 1024 |
| [ ] | 275 | Minimum Interval to Include Each Query | Sort + heap | 🔴 | LC 1851 |
| [ ] | 276 | Range Module | Interval structure | 🔴 | LC 715 |
| [ ] | 277 | The Skyline Problem | Sweep + heap | 🔴 | LC 218 |
| [ ] | 278 | Car Pooling | Sweep / difference array | 🟡 | LC 1094 |
| [ ] | 279 | Maximum Number of Events That Can Be Attended | Sort + heap | 🟡 | LC 1353 |
| [ ] | 280 | Find Right Interval | Sort + BS | 🟡 | LC 436 |

---

# PHASE 9 — Kadane & Subarray Optimization
**Pattern:** Max/min subarray, Running best ending here

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 281 | Maximum Subarray | Kadane | 🟡 | LC 53 |
| [ ] | 282 | Print the Maximum Subarray itself (indices) | Kadane + indices | 🟡 | GFG |
| [ ] | 283 | Maximum Product Subarray | Kadane (max/min) | 🟡 | LC 152 |
| [ ] | 284 | Maximum Sum Circular Subarray | Kadane + total − min | 🟡 | LC 918 |
| [ ] | 285 | Maximum Absolute Sum of Any Subarray | Kadane (both) | 🟡 | LC 1749 |
| [ ] | 286 | Longest Turbulent Subarray | Kadane-like | 🟡 | LC 978 |
| [ ] | 287 | Maximum Subarray Sum with One Deletion | Kadane + state | 🟡 | LC 1186 |
| [ ] | 288 | Best Time to Buy & Sell Stock | Running min | 🟢 | LC 121 |
| [ ] | 289 | Max Consecutive Ones | Streak | 🟢 | LC 485 |
| [ ] | 290 | Longest Mountain in Array | Up-down scan | 🟡 | LC 845 |
| [ ] | 291 | Longest Alternating Subarray | Scan | 🟢 | LC 2765 |
| [ ] | 292 | Maximum Ascending Subarray Sum | Scan | 🟢 | LC 1800 |
| [ ] | 293 | Count Subarrays With Score Less Than K | Window | 🔴 | LC 2302 |
| [ ] | 294 | Maximum Sum of Two Non-Overlapping Subarrays | Prefix + Kadane | 🟡 | LC 1031 |
| [ ] | 295 | Minimum Size Subarray in Infinite Array | Prefix + hash | 🟡 | LC 2875 |
| [ ] | 296 | Longest Subarray With Maximum Bitwise AND | Scan | 🟡 | LC 2419 |
| [ ] | 297 | Maximum Subsequence Score | Sort + heap | 🟡 | LC 2542 |
| [ ] | 298 | Maximum Sum Rectangle in 2D (Kadane on rows) | 2D Kadane | 🔴 | GFG |
| [ ] | 299 | Number of Subarrays with Bounded Maximum | Counting / scan | 🟡 | LC 795 |
| [ ] | 300 | Maximum Alternating Subsequence Sum | Greedy / DP | 🟡 | LC 1911 |

---

# PHASE 10 — Prefix Sum + HashMap (Subarray Counting Patterns)
**Pattern:** `prefix[j] - prefix[i] = K` → lookup in map

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 301 | Subarray Sum Equals K | Prefix + map | 🟡 | LC 560 |
| [ ] | 302 | Contiguous Array | Prefix (0→-1) + map | 🟡 | LC 525 |
| [ ] | 303 | Subarray Sums Divisible by K | Prefix mod K | 🟡 | LC 974 |
| [ ] | 304 | Continuous Subarray Sum | Prefix mod K + index | 🟡 | LC 523 |
| [ ] | 305 | Make Sum Divisible by P | Prefix mod P | 🟡 | LC 1590 |
| [ ] | 306 | Maximum Size Subarray Sum Equals k | Prefix + first index | 🟡 | LC 325 |
| [ ] | 307 | Binary Subarrays With Sum | Prefix + map | 🟡 | LC 930 |
| [ ] | 308 | Count Number of Nice Subarrays | Prefix odd count | 🟡 | LC 1248 |
| [ ] | 309 | Subarray with Given XOR (Count) | Prefix XOR + map | 🟡 | GFG/IB |
| [ ] | 310 | Longest Well-Performing Interval | Prefix + first index | 🟡 | LC 1124 |
| [ ] | 311 | Find Longest Subarray With Equal Count of Letters and Numbers | Prefix + map | 🟡 | LC (Cracking) |
| [ ] | 312 | Number of Submatrices That Sum to Target | 2D prefix + map | 🔴 | LC 1074 |
| [ ] | 313 | Max Sum of Rectangle No Larger Than K | 2D prefix + TreeSet | 🔴 | LC 363 |
| [ ] | 314 | Count Subarrays with Median K | Prefix balance + map | 🔴 | LC 2488 |
| [ ] | 315 | Count of Range Sum | Prefix + merge sort/BIT | 🔴 | LC 327 |
| [ ] | 316 | Minimum Operations to Reduce X to Zero | Prefix + map | 🟡 | LC 1658 |
| [ ] | 317 | Subarray Sum Equals K (negative numbers allowed) | Prefix + map | 🟡 | LC 560 |
| [ ] | 318 | Number of Zero-Filled Subarrays | Counting runs | 🟡 | LC 2348 |
| [ ] | 319 | Count Subarrays With Even Product / Count of subarrays with odd sum | Parity prefix | 🟡 | LC 1524 |
| [ ] | 320 | Find the Longest Balanced Substring / Subarray | Prefix + map | 🟡 | misc |

---

# PHASE 11 — Index as Hash / Cyclic Sort
**Pattern:** Use the array itself as a hash (values in range 1..N)

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 321 | Missing Number | Cyclic / XOR / sum | 🟢 | LC 268 |
| [ ] | 322 | Find the Duplicate Number | Cyclic / Floyd | 🟡 | LC 287 |
| [ ] | 323 | Find All Numbers Disappeared in an Array | Negative marking | 🟢 | LC 448 |
| [ ] | 324 | Find All Duplicates in an Array | Negative marking | 🟡 | LC 442 |
| [ ] | 325 | Set Mismatch | Cyclic / marking | 🟢 | LC 645 |
| [ ] | 326 | First Missing Positive | Cyclic sort | 🔴 | LC 41 |
| [ ] | 327 | Couples Holding Hands | Cycle / swap | 🔴 | LC 765 |
| [ ] | 328 | Kth Missing Positive Number | Scan / Binary search | 🟢 | LC 1539 |
| [ ] | 329 | Missing Element in Sorted Array | Binary search | 🟡 | LC 1060 |
| [ ] | 330 | Find Missing and Repeating (GFG) | Cyclic / math | 🟡 | GFG |
| [ ] | 331 | Smallest Missing Non-negative (Mex of array) | Cyclic / set | 🟢 | GFG |
| [ ] | 332 | Array Nesting | Visited marking | 🟡 | LC 565 |
| [ ] | 333 | Rotate Image (index mapping) | Index mapping | 🟡 | LC 48 |
| [ ] | 334 | Game of Life (in-place state encoding) | In-place encoding | 🟡 | LC 289 |
| [ ] | 335 | Find the Missing & Duplicate in Matrix | Math / hash | 🟢 | LC 2965 |

---

# PHASE 12 — Binary Search on Arrays
**Pattern:** Sorted search, Rotated array, Search on answer space

### 12A — Classic Binary Search
| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 336 | Binary Search | Basic BS | 🟢 | LC 704 |
| [ ] | 337 | Search Insert Position | Lower bound | 🟢 | LC 35 |
| [ ] | 338 | First and Last Position of Element | Lower/upper bound | 🟡 | LC 34 |
| [ ] | 339 | Count occurrences in sorted array | Lower/upper bound | 🟢 | GFG |
| [ ] | 340 | Floor and Ceil in Sorted Array | BS variants | 🟢 | GFG |
| [ ] | 341 | Sqrt(x) | BS on answer | 🟢 | LC 69 |
| [ ] | 342 | Peak Index in a Mountain Array | BS on slope | 🟡 | LC 852 |
| [ ] | 343 | Find Peak Element | BS on slope | 🟡 | LC 162 |
| [ ] | 344 | Single Element in a Sorted Array | BS on index parity | 🟡 | LC 540 |
| [ ] | 345 | Find in Mountain Array | BS ×3 | 🔴 | LC 1095 |
| [ ] | 346 | Find K Closest Elements | BS + window | 🟡 | LC 658 |
| [ ] | 347 | Special Array With X Elements >= X | BS / counting | 🟢 | LC 1608 |
| [ ] | 348 | Count Negative Numbers in a Sorted Matrix | Staircase / BS | 🟢 | LC 1351 |
| [ ] | 349 | Arranging Coins | BS / math | 🟢 | LC 441 |
| [ ] | 350 | Valid Perfect Square | BS | 🟢 | LC 367 |

### 12B — Rotated / Modified Sorted Arrays
| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 351 | Search in Rotated Sorted Array | Modified BS | 🟡 | LC 33 |
| [ ] | 352 | Search in Rotated Sorted Array II (duplicates) | Modified BS | 🟡 | LC 81 |
| [ ] | 353 | Find Minimum in Rotated Sorted Array | Modified BS | 🟡 | LC 153 |
| [ ] | 354 | Find Minimum in Rotated Sorted Array II | Modified BS | 🔴 | LC 154 |
| [ ] | 355 | Number of times array is rotated | Min index | 🟡 | GFG |
| [ ] | 356 | Check if Array Is Sorted and Rotated | Scan | 🟢 | LC 1752 |
| [ ] | 357 | Search in a Sorted Array of Unknown Size | Exponential search | 🟡 | LC 702 |
| [ ] | 358 | Search a 2D Matrix | BS on flattened | 🟡 | LC 74 |
| [ ] | 359 | Search a 2D Matrix II | Staircase | 🟡 | LC 240 |
| [ ] | 360 | Find First and Last in Rotated array | Combined | 🟡 | misc |

### 12C — Binary Search on Answer
| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 361 | Koko Eating Bananas | BS on answer | 🟡 | LC 875 |
| [ ] | 362 | Capacity To Ship Packages Within D Days | BS on answer | 🟡 | LC 1011 |
| [ ] | 363 | Minimum Number of Days to Make m Bouquets | BS on answer | 🟡 | LC 1482 |
| [ ] | 364 | Split Array Largest Sum | BS on answer | 🔴 | LC 410 |
| [ ] | 365 | Painter's Partition / Allocate Books | BS on answer | 🔴 | GFG |
| [ ] | 366 | Aggressive Cows | BS on answer | 🔴 | SPOJ / GFG |
| [ ] | 367 | Find the Smallest Divisor Given a Threshold | BS on answer | 🟡 | LC 1283 |
| [ ] | 368 | Minimized Maximum of Products Distributed to Any Store | BS on answer | 🟡 | LC 2064 |
| [ ] | 369 | Magnetic Force Between Two Balls | BS on answer | 🟡 | LC 1552 |
| [ ] | 370 | Minimum Time to Complete Trips | BS on answer | 🟡 | LC 2187 |
| [ ] | 371 | Kth Smallest Element in a Sorted Matrix | BS on value | 🟡 | LC 378 |
| [ ] | 372 | Find K-th Smallest Pair Distance | BS + two pointers | 🔴 | LC 719 |
| [ ] | 373 | Median of Two Sorted Arrays | BS on partition | 🔴 | LC 4 |
| [ ] | 374 | Kth Element of Two Sorted Arrays | BS on partition | 🔴 | GFG |
| [ ] | 375 | Median in a Row-wise Sorted Matrix | BS on value | 🔴 | GFG |
| [ ] | 376 | Maximum Candies Allocated to K Children | BS on answer | 🟡 | LC 2226 |
| [ ] | 377 | Minimum Limit of Balls in a Bag | BS on answer | 🟡 | LC 1760 |
| [ ] | 378 | Maximum Running Time of N Computers | BS on answer | 🔴 | LC 2141 |
| [ ] | 379 | Smallest Rectangle Enclosing Black Pixels | BS 2D | 🔴 | LC 302 |
| [ ] | 380 | Longest Increasing Subsequence (BS version, O(n log n)) | Patience sorting | 🟡 | LC 300 |

---

# PHASE 13 — Matrix / 2D Arrays
**Pattern:** Traversal patterns, In-place transformation, Spiral, Diagonal

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 381 | Transpose Matrix | Index swap | 🟢 | LC 867 |
| [ ] | 382 | Flipping an Image | Reverse + invert | 🟢 | LC 832 |
| [ ] | 383 | Rotate Image | Transpose + reverse | 🟡 | LC 48 |
| [ ] | 384 | Spiral Matrix | Boundary shrink | 🟡 | LC 54 |
| [ ] | 385 | Spiral Matrix II | Boundary shrink | 🟡 | LC 59 |
| [ ] | 386 | Spiral Matrix III | Simulation | 🟡 | LC 885 |
| [ ] | 387 | Set Matrix Zeroes | In-place marking | 🟡 | LC 73 |
| [ ] | 388 | Diagonal Traverse | Diagonal | 🟡 | LC 498 |
| [ ] | 389 | Pascal's Triangle | Build rows | 🟢 | LC 118 |
| [ ] | 390 | Pascal's Triangle II | Row only | 🟢 | LC 119 |
| [ ] | 391 | Matrix Diagonal Sum | Traversal | 🟢 | LC 1572 |
| [ ] | 392 | Toeplitz Matrix | Diagonal compare | 🟢 | LC 766 |
| [ ] | 393 | Lucky Numbers in a Matrix | Row-min / col-max | 🟢 | LC 1380 |
| [ ] | 394 | Reshape the Matrix | Index mapping | 🟢 | LC 566 |
| [ ] | 395 | Valid Sudoku | Hash sets | 🟡 | LC 36 |
| [ ] | 396 | Sudoku Solver | Backtracking | 🔴 | LC 37 |
| [ ] | 397 | Game of Life | In-place state encoding | 🟡 | LC 289 |
| [ ] | 398 | Search a 2D Matrix | BS | 🟡 | LC 74 |
| [ ] | 399 | Search a 2D Matrix II | Staircase | 🟡 | LC 240 |
| [ ] | 400 | Kth Smallest Element in a Sorted Matrix | BS / heap | 🟡 | LC 378 |
| [ ] | 401 | Maximal Square | DP | 🟡 | LC 221 |
| [ ] | 402 | Maximal Rectangle | Histogram + stack | 🔴 | LC 85 |
| [ ] | 403 | Number of Islands | DFS/BFS grid | 🟡 | LC 200 |
| [ ] | 404 | Max Area of Island | DFS grid | 🟡 | LC 695 |
| [ ] | 405 | Flood Fill | DFS grid | 🟢 | LC 733 |
| [ ] | 406 | Rotting Oranges | Multi-source BFS | 🟡 | LC 994 |
| [ ] | 407 | 01 Matrix | Multi-source BFS | 🟡 | LC 542 |
| [ ] | 408 | Minimum Path Sum | Grid DP | 🟡 | LC 64 |
| [ ] | 409 | Unique Paths | Grid DP | 🟡 | LC 62 |
| [ ] | 410 | Unique Paths II | Grid DP | 🟡 | LC 63 |
| [ ] | 411 | Triangle | DP on triangle | 🟡 | LC 120 |
| [ ] | 412 | Count Square Submatrices with All Ones | DP | 🟡 | LC 1277 |
| [ ] | 413 | Sort the Matrix Diagonally | Diagonal sort | 🟡 | LC 1329 |
| [ ] | 414 | Largest Plus Sign / Largest Local Values | Scan | 🟡 | LC 764 |
| [ ] | 415 | Range Sum Query 2D – Immutable | 2D prefix sum | 🟡 | LC 304 |
| [ ] | 416 | Pacific Atlantic Water Flow | Multi-source DFS | 🟡 | LC 417 |
| [ ] | 417 | Surrounded Regions | Border DFS | 🟡 | LC 130 |
| [ ] | 418 | Word Search | Backtracking | 🟡 | LC 79 |
| [ ] | 419 | Longest Increasing Path in a Matrix | DFS + memo | 🔴 | LC 329 |
| [ ] | 420 | Shortest Path in Binary Matrix | BFS | 🟡 | LC 1091 |

---

# PHASE 14 — Monotonic Stack & Deque on Arrays
**Pattern:** Next greater / smaller, histogram, window max

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 421 | Next Greater Element I | Monotonic stack | 🟢 | LC 496 |
| [ ] | 422 | Next Greater Element II (circular) | Monotonic stack ×2 | 🟡 | LC 503 |
| [ ] | 423 | Daily Temperatures | Monotonic stack | 🟡 | LC 739 |
| [ ] | 424 | Next Smaller Element | Monotonic stack | 🟡 | GFG |
| [ ] | 425 | Previous Smaller / Greater Element | Monotonic stack | 🟡 | GFG |
| [ ] | 426 | Stock Span Problem | Monotonic stack | 🟡 | GFG |
| [ ] | 427 | Online Stock Span | Monotonic stack | 🟡 | LC 901 |
| [ ] | 428 | Largest Rectangle in Histogram | Monotonic stack | 🔴 | LC 84 |
| [ ] | 429 | Maximal Rectangle | Histogram per row | 🔴 | LC 85 |
| [ ] | 430 | Trapping Rain Water (stack version) | Monotonic stack | 🔴 | LC 42 |
| [ ] | 431 | Sum of Subarray Minimums | Contribution | 🟡 | LC 907 |
| [ ] | 432 | Sum of Subarray Ranges | Contribution | 🟡 | LC 2104 |
| [ ] | 433 | Remove K Digits | Monotonic stack | 🟡 | LC 402 |
| [ ] | 434 | Remove Duplicate Letters | Monotonic stack | 🟡 | LC 316 |
| [ ] | 435 | 132 Pattern | Stack + suffix min | 🟡 | LC 456 |
| [ ] | 436 | Final Prices With a Special Discount | Monotonic stack | 🟢 | LC 1475 |
| [ ] | 437 | Car Fleet | Sort + stack | 🟡 | LC 853 |
| [ ] | 438 | Asteroid Collision | Stack simulation | 🟡 | LC 735 |
| [ ] | 439 | Sliding Window Maximum | Monotonic deque | 🔴 | LC 239 |
| [ ] | 440 | Shortest Subarray with Sum at Least K | Monotonic deque | 🔴 | LC 862 |
| [ ] | 441 | Jump Game VI | DP + deque | 🟡 | LC 1696 |
| [ ] | 442 | Constrained Subsequence Sum | DP + deque | 🔴 | LC 1425 |
| [ ] | 443 | Number of Visible People in a Queue | Monotonic stack | 🔴 | LC 1944 |
| [ ] | 444 | Maximum Width Ramp | Monotonic stack | 🟡 | LC 962 |
| [ ] | 445 | Max Chunks To Make Sorted II | Stack | 🔴 | LC 768 |
| [ ] | 446 | Visible Buildings / Count Buildings Facing Sunset | Stack | 🟢 | misc |
| [ ] | 447 | Steps to Make Array Non-decreasing | Stack + DP | 🔴 | LC 2289 |
| [ ] | 448 | Maximum Subarray Min-Product | Stack + prefix | 🟡 | LC 1856 |
| [ ] | 449 | Longest Valid Parentheses (array view) | Stack | 🔴 | LC 32 |
| [ ] | 450 | Largest Rectangle with Sum Constraints (stack practice) | Stack | 🔴 | misc |

---

# PHASE 15 — Heap / Priority Queue on Arrays
**Pattern:** Top-K, K-way merge, Two heaps

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 451 | Kth Largest Element in an Array | Min-heap size K | 🟡 | LC 215 |
| [ ] | 452 | Kth Largest Element in a Stream | Min-heap | 🟢 | LC 703 |
| [ ] | 453 | Last Stone Weight | Max-heap | 🟢 | LC 1046 |
| [ ] | 454 | Top K Frequent Elements | Freq + heap | 🟡 | LC 347 |
| [ ] | 455 | K Closest Points to Origin | Heap | 🟡 | LC 973 |
| [ ] | 456 | Find K Pairs with Smallest Sums | Heap | 🟡 | LC 373 |
| [ ] | 457 | Merge K Sorted Arrays | K-way merge | 🟡 | GFG |
| [ ] | 458 | Smallest Range Covering Elements from K Lists | K-way heap | 🔴 | LC 632 |
| [ ] | 459 | Find Median from Data Stream | Two heaps | 🔴 | LC 295 |
| [ ] | 460 | Sliding Window Median | Two heaps | 🔴 | LC 480 |
| [ ] | 461 | Reorganize String | Max-heap | 🟡 | LC 767 |
| [ ] | 462 | Task Scheduler | Heap / math | 🟡 | LC 621 |
| [ ] | 463 | Minimum Cost to Connect Sticks | Min-heap | 🟡 | LC 1167 |
| [ ] | 464 | Furthest Building You Can Reach | Heap | 🟡 | LC 1642 |
| [ ] | 465 | Maximum Performance of a Team | Sort + heap | 🔴 | LC 1383 |
| [ ] | 466 | IPO | Two heaps | 🔴 | LC 502 |
| [ ] | 467 | Meeting Rooms II | Heap | 🟡 | LC 253 |
| [ ] | 468 | Maximum Product After K Increments | Min-heap | 🟡 | LC 2233 |
| [ ] | 469 | Kth Smallest Element in a Sorted Matrix | Heap | 🟡 | LC 378 |
| [ ] | 470 | Ugly Number II | Heap / DP | 🟡 | LC 264 |
| [ ] | 471 | Super Ugly Number | Heap / pointers | 🟡 | LC 313 |
| [ ] | 472 | Sort Characters By Frequency | Freq + heap | 🟡 | LC 451 |
| [ ] | 473 | Remove Stones to Minimize Total | Max-heap | 🟡 | LC 1962 |
| [ ] | 474 | Total Cost to Hire K Workers | Two heaps | 🟡 | LC 2462 |
| [ ] | 475 | Heap Sort (implement) | Heapify | 🟡 | GFG |
| [ ] | 476 | Sort a K-Sorted (Nearly Sorted) Array | Min-heap size K+1 | 🟡 | GFG |
| [ ] | 477 | Minimum Number of Refueling Stops | Max-heap | 🔴 | LC 871 |
| [ ] | 478 | Maximum Sum Combination from Two Arrays | Heap | 🟡 | GFG |
| [ ] | 479 | Find K Closest Elements | Heap / BS | 🟡 | LC 658 |
| [ ] | 480 | Process Tasks Using Servers | Two heaps | 🟡 | LC 1882 |

---

# PHASE 16 — Bit Manipulation on Arrays
**Pattern:** XOR tricks, Bitmask, Bit counting

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 481 | Single Number | XOR | 🟢 | LC 136 |
| [ ] | 482 | Single Number II | Bit counting | 🟡 | LC 137 |
| [ ] | 483 | Single Number III | XOR + lowest set bit | 🟡 | LC 260 |
| [ ] | 484 | Missing Number (XOR) | XOR | 🟢 | LC 268 |
| [ ] | 485 | Find the Duplicate (XOR variants) | XOR | 🟡 | misc |
| [ ] | 486 | Find Two Non-Repeating Elements | XOR | 🟡 | GFG |
| [ ] | 487 | Number of 1 Bits | Brian Kernighan | 🟢 | LC 191 |
| [ ] | 488 | Counting Bits | DP + bits | 🟢 | LC 338 |
| [ ] | 489 | Hamming Distance / Total Hamming Distance | Bit counting per position | 🟡 | LC 461 / 477 |
| [ ] | 490 | Maximum XOR of Two Numbers in an Array | Trie / bitmask | 🟡 | LC 421 |
| [ ] | 491 | Subsets via Bitmask | Bitmask enumeration | 🟡 | LC 78 |
| [ ] | 492 | XOR Queries of a Subarray | Prefix XOR | 🟡 | LC 1310 |
| [ ] | 493 | Decode XORed Array | XOR | 🟢 | LC 1720 |
| [ ] | 494 | Decode XORed Permutation | XOR | 🟡 | LC 1734 |
| [ ] | 495 | Minimum Flips to Make a OR b Equal to c | Bits | 🟡 | LC 1318 |
| [ ] | 496 | Bitwise AND of Numbers Range | Common prefix | 🟡 | LC 201 |
| [ ] | 497 | Sum of All Subset XOR Totals | Bit math | 🟢 | LC 1863 |
| [ ] | 498 | Longest Nice Subarray | Window + bit | 🟡 | LC 2401 |
| [ ] | 499 | Neighboring Bitwise XOR | XOR | 🟡 | LC 2683 |
| [ ] | 500 | Find the Maximum Sequence Value / Maximum OR | Bits | 🔴 | misc |
| [ ] | 501 | Count Triplets That Can Form Two Arrays of Equal XOR | Prefix XOR | 🟡 | LC 1442 |
| [ ] | 502 | Minimum One Bit Operations / Gray code | Bits | 🔴 | LC 1611 |

---

# PHASE 17 — Permutation, Math & Number Tricks on Arrays

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 503 | Next Permutation | Find breakpoint, swap, reverse | 🟡 | LC 31 |
| [ ] | 504 | Previous Permutation With One Swap | Breakpoint | 🟡 | LC 1053 |
| [ ] | 505 | Permutation Sequence (k-th permutation) | Factorial number system | 🔴 | LC 60 |
| [ ] | 506 | Next Greater Element III | Next permutation | 🟡 | LC 556 |
| [ ] | 507 | Majority Element (Boyer-Moore) | Voting | 🟢 | LC 169 |
| [ ] | 508 | Majority Element II | Voting | 🟡 | LC 229 |
| [ ] | 509 | Product of Array Except Self | Prefix/suffix | 🟡 | LC 238 |
| [ ] | 510 | Plus One / Add to Array-Form of Integer | Carry | 🟢 | LC 989 |
| [ ] | 511 | Multiply Strings (array digits) | Digit multiplication | 🟡 | LC 43 |
| [ ] | 512 | Factorial of Large Number (array) | Big number | 🟡 | GFG |
| [ ] | 513 | Pow(x, n) | Fast exponent | 🟡 | LC 50 |
| [ ] | 514 | GCD of Array / Greatest Common Divisor of Array | GCD | 🟢 | LC 1979 |
| [ ] | 515 | Find Greatest Common Divisor / LCM of Array | GCD | 🟢 | GFG |
| [ ] | 516 | Count Primes (Sieve) | Sieve | 🟡 | LC 204 |
| [ ] | 517 | Rearrange Array in Increasing-Decreasing Order | Sort / two pointers | 🟢 | GFG |
| [ ] | 518 | Largest Perimeter Triangle | Sort + greedy | 🟢 | LC 976 |
| [ ] | 519 | Maximum Gap | Bucket / radix | 🔴 | LC 164 |
| [ ] | 520 | Pairs of Songs With Total Durations Divisible by 60 | Remainder count | 🟡 | LC 1010 |
| [ ] | 521 | Count Pairs in Two Arrays | Sort + two pointers | 🟡 | GFG |
| [ ] | 522 | Minimum Number of Increments on Subarrays to Form Target | Greedy diff | 🔴 | LC 1526 |
| [ ] | 523 | Candy Crush (1D) / Remove Consecutive | Stack | 🟡 | misc |
| [ ] | 524 | Rotate Function | Math / prefix | 🟡 | LC 396 |
| [ ] | 525 | Arithmetic Slices | Counting streak | 🟡 | LC 413 |
| [ ] | 526 | Can Make Arithmetic Progression From Sequence | Sort / hash | 🟢 | LC 1502 |
| [ ] | 527 | Beautiful Array | Divide & conquer | 🟡 | LC 932 |
| [ ] | 528 | Subsets with duplicates count (math) | Counting | 🟡 | misc |

---

# PHASE 18 — Backtracking on Arrays
**Pattern:** Choose → Explore → Un-choose

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 529 | Subsets | Include/exclude | 🟡 | LC 78 |
| [ ] | 530 | Subsets II (duplicates) | Skip duplicates | 🟡 | LC 90 |
| [ ] | 531 | Permutations | Used[] / swap | 🟡 | LC 46 |
| [ ] | 532 | Permutations II | Skip duplicates | 🟡 | LC 47 |
| [ ] | 533 | Combination Sum | Unbounded pick | 🟡 | LC 39 |
| [ ] | 534 | Combination Sum II | Skip duplicates | 🟡 | LC 40 |
| [ ] | 535 | Combination Sum III | Pick k from 1–9 | 🟡 | LC 216 |
| [ ] | 536 | Combinations | n choose k | 🟡 | LC 77 |
| [ ] | 537 | Partition to K Equal Sum Subsets | Backtracking + prune | 🟡 | LC 698 |
| [ ] | 538 | Matchsticks to Square | Backtracking | 🟡 | LC 473 |
| [ ] | 539 | Letter Combinations of a Phone Number | Backtracking | 🟡 | LC 17 |
| [ ] | 540 | N-Queens | Backtracking + arrays | 🔴 | LC 51 |
| [ ] | 541 | Sudoku Solver | Backtracking | 🔴 | LC 37 |
| [ ] | 542 | Word Search | Grid backtracking | 🟡 | LC 79 |
| [ ] | 543 | Generate Parentheses | Backtracking | 🟡 | LC 22 |
| [ ] | 544 | Palindrome Partitioning | Backtracking | 🟡 | LC 131 |
| [ ] | 545 | Beautiful Arrangement | Backtracking | 🟡 | LC 526 |
| [ ] | 546 | Increasing Subsequences | Backtracking + set | 🟡 | LC 491 |
| [ ] | 547 | Rat in a Maze | Grid backtracking | 🟡 | GFG |
| [ ] | 548 | Subset Sum (all subsets with sum K) | Backtracking | 🟡 | GFG |
| [ ] | 549 | Fair Distribution of Cookies | Backtracking | 🟡 | LC 2305 |
| [ ] | 550 | Maximum Length of a Concatenated String with Unique Characters | Backtracking + bitmask | 🟡 | LC 1239 |

---

# PHASE 19 — DP on Arrays
**Pattern:** 1D DP, Subsequence DP, Knapsack-style

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 551 | Climbing Stairs | 1D DP | 🟢 | LC 70 |
| [ ] | 552 | House Robber | Pick/skip | 🟡 | LC 198 |
| [ ] | 553 | House Robber II | Circular | 🟡 | LC 213 |
| [ ] | 554 | Min Cost Climbing Stairs | 1D DP | 🟢 | LC 746 |
| [ ] | 555 | Delete and Earn | Freq + house robber | 🟡 | LC 740 |
| [ ] | 556 | Maximum Sum of Non-Adjacent Elements | Pick/skip | 🟡 | GFG |
| [ ] | 557 | Longest Increasing Subsequence | LIS DP / BS | 🟡 | LC 300 |
| [ ] | 558 | Number of Longest Increasing Subsequence | LIS + count | 🟡 | LC 673 |
| [ ] | 559 | Russian Doll Envelopes | Sort + LIS | 🔴 | LC 354 |
| [ ] | 560 | Longest Bitonic Subsequence | LIS + LDS | 🟡 | GFG |
| [ ] | 561 | Maximum Sum Increasing Subsequence | LIS variant | 🟡 | GFG |
| [ ] | 562 | Largest Divisible Subset | LIS variant | 🟡 | LC 368 |
| [ ] | 563 | Longest Arithmetic Subsequence | DP + hash | 🟡 | LC 1027 |
| [ ] | 564 | Longest Arithmetic Subsequence of Given Difference | DP + hash | 🟡 | LC 1218 |
| [ ] | 565 | Longest Common Subsequence (arrays) | 2D DP | 🟡 | LC 1143 |
| [ ] | 566 | Maximum Length of Repeated Subarray | 2D DP | 🟡 | LC 718 |
| [ ] | 567 | Partition Equal Subset Sum | 0/1 Knapsack | 🟡 | LC 416 |
| [ ] | 568 | Target Sum | Knapsack + count | 🟡 | LC 494 |
| [ ] | 569 | Coin Change | Unbounded knapsack | 🟡 | LC 322 |
| [ ] | 570 | Coin Change II | Unbounded count | 🟡 | LC 518 |
| [ ] | 571 | Subset Sum Problem | 0/1 Knapsack | 🟡 | GFG |
| [ ] | 572 | Minimum Subset Sum Difference | Knapsack | 🟡 | GFG |
| [ ] | 573 | Last Stone Weight II | Knapsack | 🟡 | LC 1049 |
| [ ] | 574 | Jump Game (DP view) | DP | 🟡 | LC 55 |
| [ ] | 575 | Jump Game II (DP view) | DP | 🟡 | LC 45 |
| [ ] | 576 | Best Time to Buy and Sell Stock with Cooldown | State DP | 🟡 | LC 309 |
| [ ] | 577 | Best Time to Buy and Sell Stock III | State DP | 🔴 | LC 123 |
| [ ] | 578 | Best Time to Buy and Sell Stock IV | State DP | 🔴 | LC 188 |
| [ ] | 579 | Best Time to Buy and Sell Stock with Transaction Fee | State DP | 🟡 | LC 714 |
| [ ] | 580 | Maximum Subarray (DP view) | DP | 🟡 | LC 53 |
| [ ] | 581 | Maximum Product Subarray (DP view) | DP | 🟡 | LC 152 |
| [ ] | 582 | Word Break (array of words) | DP | 🟡 | LC 139 |
| [ ] | 583 | Burst Balloons | Interval DP | 🔴 | LC 312 |
| [ ] | 584 | Minimum Cost Tree From Leaf Values | Stack / DP | 🟡 | LC 1130 |
| [ ] | 585 | Matrix Chain Multiplication (array of dims) | Interval DP | 🔴 | GFG |
| [ ] | 586 | Egg Dropping / Predict the Winner (array game DP) | Game DP | 🔴 | LC 486 |
| [ ] | 587 | Stone Game | Game DP | 🟡 | LC 877 |
| [ ] | 588 | Minimum Falling Path Sum | Grid DP | 🟡 | LC 931 |
| [ ] | 589 | Cherry Pickup | 3D DP | 🔴 | LC 741 |
| [ ] | 590 | Count Number of Teams | DP / prefix | 🟡 | LC 1395 |

---

# PHASE 20 — Range Query Structures
**Pattern:** Answer many queries / updates efficiently

| ✔ | # | Problem | Pattern | Level | Source |
|---|---|---------|---------|-------|--------|
| [ ] | 591 | Range Sum Query – Immutable | Prefix sum | 🟢 | LC 303 |
| [ ] | 592 | Range Sum Query – Mutable | BIT / Segment tree | 🟡 | LC 307 |
| [ ] | 593 | Range Sum Query 2D – Mutable | 2D BIT | 🔴 | LC 308 |
| [ ] | 594 | Count of Smaller Numbers After Self | BIT / merge sort | 🔴 | LC 315 |
| [ ] | 595 | Count of Range Sum | BIT / merge sort | 🔴 | LC 327 |
| [ ] | 596 | Reverse Pairs | BIT / merge sort | 🔴 | LC 493 |
| [ ] | 597 | Falling Squares | Segment tree | 🔴 | LC 699 |
| [ ] | 598 | The Skyline Problem | Segment tree / heap | 🔴 | LC 218 |
| [ ] | 599 | Range Minimum Query (Sparse Table) | Sparse table | 🟡 | CSES / GFG |
| [ ] | 600 | Static Range Sum Queries | Prefix sum | 🟢 | CSES 1646 |
| [ ] | 601 | Static Range Minimum Queries | Sparse table | 🟡 | CSES 1647 |
| [ ] | 602 | Dynamic Range Sum Queries | BIT / Segtree | 🟡 | CSES 1648 |
| [ ] | 603 | Dynamic Range Minimum Queries | Segtree | 🟡 | CSES 1649 |
| [ ] | 604 | Range Update Queries | BIT / diff | 🟡 | CSES 1651 |
| [ ] | 605 | Forest Queries (2D prefix) | 2D prefix sum | 🟡 | CSES 1652 |
| [ ] | 606 | Range Sum with Lazy Propagation | Lazy segtree | 🔴 | GFG |
| [ ] | 607 | Block Placement / Sqrt Decomposition basics | Sqrt decomposition | 🔴 | misc |
| [ ] | 608 | Number of Longest Increasing Subsequence (segtree version) | Segtree | 🔴 | LC 673 |
| [ ] | 609 | Longest Increasing Subsequence II | Segtree DP | 🔴 | LC 2407 |
| [ ] | 610 | Queries on Number of Points Inside a Circle (array queries) | Brute / geometry | 🟢 | LC 1828 |

---

# PHASE 21 — Interview Hards & Mixed Mastery (Final Boss Level)
Mixed patterns. Identify the pattern **before** coding.

| ✔ | # | Problem | Hint Pattern | Level | Source |
|---|---|---------|--------------|-------|--------|
| [ ] | 611 | Trapping Rain Water | Two pointers / stack | 🔴 | LC 42 |
| [ ] | 612 | Trapping Rain Water II (3D) | Heap + BFS | 🔴 | LC 407 |
| [ ] | 613 | First Missing Positive | Cyclic sort | 🔴 | LC 41 |
| [ ] | 614 | Median of Two Sorted Arrays | BS partition | 🔴 | LC 4 |
| [ ] | 615 | Sliding Window Maximum | Deque | 🔴 | LC 239 |
| [ ] | 616 | Largest Rectangle in Histogram | Stack | 🔴 | LC 84 |
| [ ] | 617 | Maximal Rectangle | Stack on rows | 🔴 | LC 85 |
| [ ] | 618 | Minimum Window Substring | Window | 🔴 | LC 76 |
| [ ] | 619 | Candy | Two-pass greedy | 🔴 | LC 135 |
| [ ] | 620 | Count of Smaller Numbers After Self | BIT / merge | 🔴 | LC 315 |
| [ ] | 621 | Max Sum of Rectangle No Larger Than K | Prefix + TreeSet | 🔴 | LC 363 |
| [ ] | 622 | Split Array Largest Sum | BS on answer | 🔴 | LC 410 |
| [ ] | 623 | Subarrays with K Different Integers | Atmost trick | 🔴 | LC 992 |
| [ ] | 624 | Longest Valid Parentheses | Stack / DP | 🔴 | LC 32 |
| [ ] | 625 | Shortest Subarray with Sum at Least K | Deque | 🔴 | LC 862 |
| [ ] | 626 | Max Chunks To Make Sorted II | Stack | 🔴 | LC 768 |
| [ ] | 627 | Find Median from Data Stream | Two heaps | 🔴 | LC 295 |
| [ ] | 628 | Merge k Sorted Lists / Arrays | Heap | 🔴 | LC 23 |
| [ ] | 629 | Sum of Subarray Minimums | Contribution + stack | 🟡 | LC 907 |
| [ ] | 630 | Number of Visible People in a Queue | Stack | 🔴 | LC 1944 |
| [ ] | 631 | Count Subarrays With Fixed Bounds | Window | 🔴 | LC 2444 |
| [ ] | 632 | Minimum Number of K Consecutive Bit Flips | Greedy + diff array | 🔴 | LC 995 |
| [ ] | 633 | Make Array Strictly Increasing | DP + BS | 🔴 | LC 1187 |
| [ ] | 634 | Reducing Dishes / Maximum Like-Time Coefficient | Sort + greedy | 🔴 | LC 1402 |
| [ ] | 635 | Minimum Number of Operations to Make Array Continuous | Sort + window | 🔴 | LC 2009 |
| [ ] | 636 | Make Array Zero by Subtracting Equal Amounts | Set | 🟢 | LC 2357 |
| [ ] | 637 | Max Value of Equation | Monotonic deque | 🔴 | LC 1499 |
| [ ] | 638 | Longest Subarray Having Maximum Sum / Largest Sum of Averages | DP | 🔴 | LC 813 |
| [ ] | 639 | Count Subarrays With Median K | Prefix balance | 🔴 | LC 2488 |
| [ ] | 640 | Smallest Range Covering Elements from K Lists | Heap + window | 🔴 | LC 632 |

---

# 🧭 Bonus Sheets (Highly Recommended Curated Lists)
Once you finish this roadmap, hit these curated lists for completeness:

| Resource | What it covers |
|----------|----------------|
| **Striver's A2Z DSA Sheet** (takeUforward) – Arrays section | ~40 array problems, beginner → hard |
| **Striver SDE Sheet** – Arrays | Interview-focused classics |
| **Love Babbar 450 DSA Sheet** – Array section | ~36 classics |
| **Blind 75** – Array problems | Must-do interview set |
| **NeetCode 150 / NeetCode 250** – Arrays & Hashing, Two Pointers, Sliding Window, Stack | Pattern-wise curated |
| **LeetCode Top Interview 150** – Array/String section | Official interview list |
| **CSES Problem Set** (Sorting & Searching, Range Queries) | Competitive programming array practice |
| **Codeforces (Div 2 A/B, rating 800–1400, tag: arrays, greedy, sortings, two pointers)** | Speed + thinking |
| **AtCoder Beginner Contest A–C** | Clean, mathematical array problems |
| **GFG "Array" topic page (Basic → Hard)** | Large volume practice |
| **HackerRank – Arrays & Problem Solving (Basic/Intermediate)** | Beginner-friendly |
| **InterviewBit – Arrays** | Medium-hard classics |

---

# 🧠 Pattern Cheat Sheet (Read this every week)

| If you see... | Think... |
|---------------|----------|
| "Subarray sum equals K" with negatives | Prefix sum + HashMap |
| "Longest / shortest subarray" with all positives | Sliding window |
| "Pair / triplet with target sum" | Sort + two pointers or hashing |
| "Sorted array" / "monotonic condition" | Binary search |
| "Minimize the maximum" / "maximize the minimum" | Binary search on answer |
| "Next greater / smaller element" | Monotonic stack |
| "Max in every window of size K" | Monotonic deque |
| "Top K / Kth largest" | Heap / Quickselect |
| "Values in range 1..N" | Cyclic sort / index as hash |
| "Range add updates, query once at end" | Difference array |
| "Many range-sum queries" | Prefix sum (static) / BIT (dynamic) |
| "Overlapping ranges" | Sort by start, merge |
| "Max subarray sum" | Kadane |
| "Count subarrays with at most K ..." | Atmost(K) − Atmost(K−1) |
| "In-place, O(1) space" | Two pointers / swap / index marking |
| "Majority element" | Boyer-Moore voting |
| "Find the unique element" | XOR |
| "Choose or skip each element" | Backtracking / DP |
| "Count pairs (i<j) with condition" | Merge sort / BIT / sort + two pointers |

---

# ✅ Daily Routine Suggestion
- **Warm-up (15 min):** Revise 1 old problem from memory.
- **New problems (2–3):** Easy → Medium following this order.
- **After solving:** Write 3 lines — *pattern used, key insight, time/space complexity*.
- **Weekly (Sunday):** Redo 5 problems you failed or needed hints on.
- **After each phase:** Take a mini-contest (virtual LeetCode contest or Codeforces Div 3).

> 💡 Quality over quantity. If you can explain *why* the pattern works and *when* it fails, you've mastered it — not just solved it.

**Happy Coding! 🚀**
