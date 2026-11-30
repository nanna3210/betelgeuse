---
notion_page_id: 3f5db6aa-17a8-8126-93c9-f091fced37d1
---
Perfect. 🔥  
Now we move into one of the most important phases in DSA:

You’ve (conceptually) covered:

- ✅ Arrays & Strings
    
- ✅ Linked List + Stack
    
- ✅ Binary Search
    
- ✅ Trees
    

Now comes:

# 🚀 PHASE 5 — BACKTRACKING (Recursion Mastery Phase)

This phase upgrades your brain from:

> Linear thinking → Exponential decision tree thinking

---

# 🧠 Why Backtracking Is Critical

Backtracking teaches:

- Recursive state exploration
    
- Decision tree modeling
    
- Constraint pruning
    
- Search space reduction
    

Without mastering this, you’ll struggle with:

- Hard DP
    
- Graph DFS
    
- Combination problems
    
- Constraint-based problems
    

---

# 🧠 Core Mental Model

Every backtracking problem is:

```
Choose
→ Explore
→ Undo
```

Or visually:

```mermaid
flowchart TD
    A[Start] --> B[Choose Option 1]
    A --> C[Choose Option 2]
    B --> D[Explore]
    C --> E[Explore]
    D --> F[Backtrack]
    E --> F
```

You’re exploring a **decision tree**.

---

# 📚 PHASE 5 STRUCTURE (100 PROBLEMS)

We divide into 5 modules:

```
Module 1 → Subsets & Basic Recursion (1–20)
Module 2 → Permutations & Combinations (21–40)
Module 3 → Constraint Backtracking (41–60)
Module 4 → Grid & Matrix DFS (61–80)
Module 5 → Advanced Backtracking (81–100)
```

---

# 🟢 MODULE 1 — Subsets & Recursion Basics (1–20)

Goal: Understand recursion tree.

1. Subsets
    
2. Subsets II
    
3. Generate All Subsequences
    
4. Power Set
    
5. Combination Sum
    
6. Combination Sum II
    
7. Letter Combinations of Phone Number
    
8. Generate Parentheses
    
9. Binary Watch
    
10. Restore IP Addresses
    

Plus variations up to 20.

Focus:

- Base case
    
- Path list
    
- Backtracking step
    

---

# 🟢 MODULE 2 — Permutations & Ordering (21–40)

Goal: Ordering matters.

21. Permutations
    
22. Permutations II
    
23. Next Permutation
    
24. Kth Permutation
    
25. Permutation Sequence
    
26. String Permutations
    
27. Unique Permutations
    
28. Rearrange String
    
29. Combination Length K
    
30. Beautiful Arrangement
    

These train factorial growth awareness.

---

# 🟢 MODULE 3 — Constraint Problems (41–60)

Now we add rules.

41. N-Queens
    
42. N-Queens II
    
43. Sudoku Solver
    
44. Word Search
    
45. Word Search II
    
46. Partition to K Equal Subsets
    
47. Palindrome Partitioning
    
48. Partition String
    
49. Split Into Fibonacci
    
50. Combination Sum III
    

These teach pruning.

---

# 🟢 MODULE 4 — Grid & DFS Backtracking (61–80)

Backtracking meets graph.

61. Number of Islands
    
62. Surrounded Regions
    
63. Flood Fill
    
64. Max Area of Island
    
65. Rotten Oranges
    
66. Pacific Atlantic Water Flow
    
67. Path with Maximum Gold
    
68. Unique Paths III
    
69. Knight Tour
    
70. Maze Solver
    

DFS + Backtracking blend.

---

# 🟢 MODULE 5 — Advanced Backtracking (81–100)

Harder ones.

81. Expression Add Operators
    
82. Remove Invalid Parentheses
    
83. Restore Array
    
84. Matchsticks to Square
    
85. Word Break II
    
86. Maximum Length Concatenated String
    
87. Tiling a Rectangle
    
88. Beautiful Arrangement II
    
89. Stickers to Spell Word
    
90. Partition Equal Subset (Backtracking Version)
    

Up to 100 with increasing difficulty.

---

# 🧠 Master Backtracking Template

```java
void backtrack(List<Integer> path, int start) {

    if (baseCondition) {
        result.add(new ArrayList<>(path));
        return;
    }

    for (int i = start; i < nums.length; i++) {

        if (shouldSkip(i)) continue;

        path.add(nums[i]);

        backtrack(path, i + 1);

        path.remove(path.size() - 1); // undo
    }
}
```

Everything follows this structure.

---

# 🎯 Completion Benchmark

Before moving to DP phase, you must:

✔ Solve N-Queens  
✔ Solve Sudoku  
✔ Solve Word Search  
✔ Explain pruning clearly  
✔ Draw recursion tree mentally

If yes → DP will feel easier.

---

# 🚀 What Comes Next After This?

After Backtracking:

# 🔥 PHASE 6 — DYNAMIC PROGRAMMING

The most powerful and feared phase.

DP becomes easier once:

- You understand recursion deeply
    
- You understand subproblem structure
    
- You understand decision trees
    

---

# 🔥 Important Question

DP is heavy.

Do you want:

1️⃣ Deep conceptual intro to DP first?  
2️⃣ Full structured DP roadmap (200 problems)?  
3️⃣ Beginner-friendly DP explanation?  
4️⃣ Or jump directly into DP phase?

We are entering elite territory now. 🚀