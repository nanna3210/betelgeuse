---
notion_page_id: 3f5db6aa-17a8-815c-af01-ca138051a5e3
---
Perfect. 🔥  
Now we enter:

# 🚀 PHASE 3 — BINARY SEARCH MASTERY

**(60 Structured Problems | Beginner → Interview Strong)**

This phase is extremely powerful.

Most candidates know basic binary search.

Very few understand:

> 🔥 Binary Search on Answer  
> 🔥 Boundary finding  
> 🔥 Monotonic condition detection

That’s what we master here.

---

# 🧠 WHY BINARY SEARCH IS CRITICAL

Binary search is not about searching in sorted array.

It is about:

```
Finding boundary in a monotonic space
```

Example pattern:

```
False False False True True True
```

Binary search finds:

- First True
    
- Last False
    
- Minimum feasible
    
- Maximum possible
    

This is senior-level skill.

---

# 📚 STRUCTURE OF PHASE 3 (60 Problems)

We divide into 5 Modules:

```
Module 1 → Basic Binary Search (1–12)
Module 2 → Boundary & Variants (13–24)
Module 3 → Rotated & Special Arrays (25–36)
Module 4 → Binary Search on Answer (37–50)
Module 5 → Advanced Hybrid Problems (51–60)
```

---

# 🟢 MODULE 1 — Basic Binary Search (1–12)

Goal: Perfect fundamentals.

1. Binary Search
    
2. Search Insert Position
    
3. First Bad Version
    
4. Find Peak Element
    
5. Guess Number Higher or Lower
    
6. Square Root of X
    
7. Valid Perfect Square
    
8. Find Smallest Letter Greater Than Target
    
9. Binary Search Recursive
    
10. Find Element in Infinite Sorted Array
    
11. Search in Nearly Sorted Array
    
12. Count Occurrences of Target
    

Focus:

- mid calculation
    
- avoiding overflow
    
- loop condition (`while (left <= right)` vs `<`)
    

---

# 🟢 MODULE 2 — Boundary Problems (13–24)

Goal: First/Last occurrence mastery.

13. Find First and Last Position
    
14. Lower Bound
    
15. Upper Bound
    
16. Find First Greater Element
    
17. Find First Smaller Element
    
18. Peak Index in Mountain Array
    
19. Find Transition Point
    
20. Count Negative Numbers in Sorted Matrix
    
21. Single Element in Sorted Array
    
22. Search 2D Matrix
    
23. Search 2D Matrix II
    
24. Minimum Difference Element
    

Key concept:

- Binary search is about boundaries.
    

---

# 🟢 MODULE 3 — Rotated & Special Arrays (25–36)

Goal: Complex search logic.

25. Search in Rotated Sorted Array
    
26. Search in Rotated Array II
    
27. Find Minimum in Rotated Array
    
28. Find Minimum II
    
29. Find Rotation Count
    
30. Search Bitonic Array
    
31. Peak in Bitonic Array
    
32. Search in Mountain Array
    
33. Find Duplicate (Binary Search Version)
    
34. Find Missing Positive (Binary Search Variation)
    
35. Median of Two Sorted Arrays
    
36. Kth Smallest in Sorted Matrix
    

These increase difficulty.

---

# 🟢 MODULE 4 — Binary Search on Answer (37–50)

🔥 MOST IMPORTANT SECTION

This separates average from strong candidates.

Pattern:

If condition looks like:

```
If X works → any larger X also works
```

or

```
If X fails → any smaller X also fails
```

Then binary search on answer.

---

Problems:

37. Koko Eating Bananas
    
38. Capacity to Ship Packages
    
39. Minimum Days to Make Bouquets
    
40. Split Array Largest Sum
    
41. Allocate Books
    
42. Aggressive Cows
    
43. Magnetic Force Between Balls
    
44. Minimum Speed to Arrive on Time
    
45. Smallest Divisor Given Threshold
    
46. Minimize Max Distance to Gas Station
    
47. Minimize Maximum Pair Difference
    
48. Maximum Candies Distributed
    
49. Find the Smallest Divisor
    
50. Maximum Value at Given Index
    

Master this section deeply.

---

# 🟢 MODULE 5 — Advanced Hybrid (51–60)

Now we mix patterns.

51. Count Smaller Numbers After Self
    
52. Median of Two Sorted Arrays (Revisit)
    
53. Find K Closest Elements
    
54. Minimize Absolute Difference
    
55. Range Frequency Query
    
56. Time Based Key Value Store
    
57. Search Suggestions System
    
58. Minimize Maximum Distance
    
59. Find Peak Element II
    
60. Optimize Wood Cutting Problem
    

---

# 🧠 KEY PATTERN IDENTIFICATION GUIDE

Ask:

1. Is array sorted?
    
2. Is answer numeric?
    
3. Can I check feasibility?
    
4. Does condition become monotonic?
    

If YES → binary search candidate.

---

# 🧠 COMMON MISTAKES

❌ Wrong loop condition  
❌ Infinite loop  
❌ Wrong mid calculation  
❌ Not shrinking search space properly  
❌ Confusing left = mid vs mid + 1

You must master template.

---

# 🧠 MASTER TEMPLATE

```java
int left = 0;
int right = n - 1;

while (left <= right) {
    int mid = left + (right - left) / 2;

    if (nums[mid] == target) {
        return mid;
    } 
    else if (nums[mid] < target) {
        left = mid + 1;
    } 
    else {
        right = mid - 1;
    }
}
```

For answer space:

```java
while (left < right) {
    int mid = left + (right - left) / 2;

    if (isPossible(mid)) {
        right = mid;
    } else {
        left = mid + 1;
    }
}
```

---

# 🎯 Completion Benchmark

Before moving to Trees:

You must:

✔ Solve Koko Eating Bananas confidently  
✔ Explain Binary Search on Answer  
✔ Identify monotonic condition instantly  
✔ Solve rotated array search in <25 minutes

If yes → Phase 4.

---

# 🚀 Next Step

Do you want:

1️⃣ 30-day drill schedule for Binary Search?  
2️⃣ Deep explanation of Binary Search on Answer with diagrams?  
3️⃣ 10 hardest problems breakdown?  
4️⃣ Move directly to Phase 4 — Trees?

We level up properly. 🔥