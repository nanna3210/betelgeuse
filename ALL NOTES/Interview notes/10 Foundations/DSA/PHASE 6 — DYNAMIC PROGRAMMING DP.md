---
notion_page_id: 3f5db6aa-17a8-81b1-99f3-fb89bc55afed
---
Perfect. 🔥  
Now we enter the phase that truly separates average candidates from strong ones:

You’ve conceptually built:

- ✅ Arrays & Strings
    
- ✅ Linked List + Stack
    
- ✅ Binary Search
    
- ✅ Trees
    
- ✅ Backtracking
    

Now comes the monster:

# 🚀 PHASE 6 — DYNAMIC PROGRAMMING (DP)

This is where interviews become serious.

Most candidates fear DP because they try to memorize.

You will not memorize.

You will understand the structure.

---

# 🧠 What Is Dynamic Programming?

DP is:

> Optimized recursion using stored subproblem results.

If recursion has:

- Overlapping subproblems
    
- Optimal substructure
    

Then DP applies.

---

# 🧠 Mental Shift

Backtracking = Explore all possibilities  
DP = Explore intelligently and reuse results

Instead of recomputing:

```
f(5) calls f(4) and f(3)
f(4) calls f(3) and f(2)
```

DP stores f(3) once.

---

# 🧠 Core DP Blueprint

Every DP problem reduces to 4 steps:

1️⃣ Define state  
2️⃣ Define transition  
3️⃣ Define base case  
4️⃣ Choose memoization or tabulation

If you can do these 4, you can solve DP.

---

# 📚 PHASE 6 STRUCTURE (200 PROBLEMS)

We divide into 7 modules:

```
Module 1 → 1D DP Basics (1–30)
Module 2 → 2D DP & Grid (31–60)
Module 3 → Subsequence DP (61–90)
Module 4 → Knapsack Pattern (91–120)
Module 5 → Partition & Interval DP (121–150)
Module 6 → DP on Trees (151–170)
Module 7 → Advanced / Hard DP (171–200)
```

---

# 🟢 MODULE 1 — 1D DP Basics (1–30)

Start simple.

1. Climbing Stairs
    
2. Fibonacci
    
3. Min Cost Climbing Stairs
    
4. House Robber
    
5. House Robber II
    
6. Maximum Sum Increasing Subsequence
    
7. Decode Ways
    
8. Coin Change
    
9. Coin Change II
    
10. Perfect Squares
    

These build recurrence understanding.

---

# 🟢 MODULE 2 — 2D DP & Grid (31–60)

Now we move to matrix state.

31. Unique Paths
    
32. Unique Paths II
    
33. Minimum Path Sum
    
34. Triangle
    
35. Dungeon Game
    
36. Maximal Square
    
37. Longest Increasing Path in Matrix
    
38. Count Square Submatrices
    
39. Cherry Pickup (intro)
    
40. Grid Game
    

These train multi-dimensional states.

---

# 🟢 MODULE 3 — Subsequence DP (61–90)

Classic interview category.

61. Longest Increasing Subsequence
    
62. Longest Common Subsequence
    
63. Longest Palindromic Subsequence
    
64. Edit Distance
    
65. Distinct Subsequences
    
66. Interleaving String
    
67. Palindrome Partitioning II
    
68. Shortest Common Supersequence
    
69. Longest Arithmetic Subsequence
    
70. Delete Operation for Two Strings
    

Subsequence DP is very common in interviews.

---

# 🟢 MODULE 4 — Knapsack Pattern (91–120)

Very important pattern.

91. 0/1 Knapsack
    
92. Partition Equal Subset
    
93. Target Sum
    
94. Last Stone Weight II
    
95. Ones and Zeroes
    
96. Rod Cutting
    
97. Minimum Subset Difference
    
98. Count Subsets with Given Sum
    
99. Unbounded Knapsack
    
100. Coin Change Variation
    

If you master knapsack, 30% DP problems become easy.

---

# 🟢 MODULE 5 — Interval & Partition DP (121–150)

Harder category.

121. Matrix Chain Multiplication
    
122. Burst Balloons
    
123. Palindrome Partitioning
    
124. Merge Stones
    
125. Scramble String
    
126. Boolean Parenthesization
    
127. Minimum Cost Tree from Leaf Values
    
128. Remove Boxes
    
129. Strange Printer
    
130. Predict the Winner
    

These are strong-medium to hard.

---

# 🟢 MODULE 6 — DP on Trees (151–170)

Combines tree recursion + DP.

151. House Robber III
    
152. Binary Tree Maximum Path Sum
    
153. Diameter Optimized
    
154. Longest Zigzag Path
    
155. Count Good Nodes
    
156. Distribute Coins in Binary Tree
    
157. Path Sum Variations
    
158. Largest BST Subtree
    
159. Count Complete Tree Nodes
    
160. Tree Coloring Problems
    

These test deep understanding.

---

# 🟢 MODULE 7 — Advanced / Hard DP (171–200)

Hard interview level.

171. Cherry Pickup II
    
172. Frog Jump
    
173. Minimum Cost to Cut Stick
    
174. Paint House II
    
175. Paint Fence
    
176. Tiling Problem
    
177. Word Break II (DP + Backtracking)
    
178. Maximum Rectangle
    
179. Longest Valid Parentheses (DP version)
    
180. Stock Buy Sell with Cooldown
    
181. Stock Buy Sell with K transactions
    
182. Stock Buy Sell with Fee
    
183. Maximum Product Subarray (DP version)
    
184. Burst Balloons optimized
    
185. Stone Game
    
186. Stone Game II
    
187. Count Palindromic Subsequences
    
188. Partition to K subsets (DP version)
    
189. Minimum Insertions to Form Palindrome  
    190–200: Variations of above patterns
    

---

# 🧠 Universal DP Template

Top-Down:

```java
int solve(int i) {
    if (base) return value;

    if (memo[i] != -1) return memo[i];

    memo[i] = transition;
    return memo[i];
}
```

Bottom-Up:

```java
for (int i = 0; i <= n; i++) {
    dp[i] = transition;
}
```

---

# 🎯 Completion Benchmark

Before moving to Graphs:

✔ Solve LIS  
✔ Solve LCS  
✔ Solve 0/1 Knapsack  
✔ Solve Edit Distance  
✔ Solve House Robber  
✔ Solve Burst Balloons

If yes → you're strong.

---

# 🚀 Final Phase After DP

# 🔥 PHASE 7 — GRAPHS

The last major structure.

Graphs combine:

- BFS
    
- DFS
    
- Shortest path
    
- Union Find
    
- Topological sort
    

---

# 🎯 Now Important Question

DP is the most challenging phase.

Do you want:

1️⃣ Beginner-friendly deep DP walkthrough first?  
2️⃣ 60-day structured DP drill plan?  
3️⃣ Pattern cheat sheet for DP?  
4️⃣ Move directly to Graphs?

Now you're entering elite territory. 🚀