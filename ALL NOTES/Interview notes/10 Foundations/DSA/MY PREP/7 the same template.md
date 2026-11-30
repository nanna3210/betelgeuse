---
notion_page_id: 3f5db6aa-17a8-81cd-bfa5-ffce5147c389
---
Here are the LeetCode problems that follow the same **same-direction two-pointer template** you've been studying (fast `i` scanner + slow `j` write-boundary + condition check).

### 🟢 The Core Four (Direct Template Matches)
These problems use the exact pattern: one pointer scans, the other marks the "kept" boundary.

| LeetCode # | Problem Name                        | Difficulty | Condition (Keep if...)             |
| :--------- | :---------------------------------- | :--------- | :--------------------------------- |
| **26**     | Remove Duplicates from Sorted Array | Easy       | `nums[i] != nums[j-1]`             |
| **27**     | Remove Element                      | Easy       | `nums[i] != val`                   |
| **283**    | Move Zeroes                         | Easy       | `nums[i] != 0` (uses **swap**)     |
| **905**    | Sort Array By Parity                | Easy       | `nums[i] % 2 == 0` (uses **swap**) |

### 🔵 Partition & Rearrangement Variants
These use the same "write boundary" logic, sometimes with swap instead of overwrite.

| LeetCode # | Problem Name | Difficulty | Key Difference |
| :--- | :--- | :--- | :--- |
| **75** | Sort Colors  | Medium | **Three pointers** (Dutch National Flag variant) |
| **2161** | Partition Array According to Given Pivot  | Medium | Partition into less-than, equal, greater-than |
| **1089** | Duplicate Zeros  | Easy | In-place shifting with write pointer |

### 🟡 Related Two-Pointer Patterns (Different Directions)
These use two pointers but move in **opposite** directions (left & right) — a different template.

| LeetCode # | Problem Name | Difficulty | Pattern Type |
| :--- | :--- | :--- | :--- |
| **167** | Two Sum II  | Medium | Opposite direction |
| **11** | Container With Most Water  | Medium | Opposite direction |
| **977** | Squares of a Sorted Array  | Easy | Opposite direction |
| **88** | Merge Sorted Array  | Easy | Merge pattern (two arrays) |

### 📝 Key Insight
The problems in the **Core Four** table share the identical skeleton:
```java
int j = 0; // or 1
for (int i = 0; i < n; i++) {
    if (condition(nums[i])) {
        // either: nums[j] = nums[i]; (overwrite)
        // or:     swap(nums[i], nums[j]); (swap)
        j++;
    }
}
return j;
```

The only difference is the **condition** you plug in. Once you master LC 26, 27, and 283, you've internalized the template and can apply it to any "keep satisfying elements" or "remove unwanted elements" problem.