---
notion_page_id: 3f5db6aa-17a8-81b1-8287-d0d9fa4a58c1
---
# 092 - Partition String Into Palindromes (Advanced)

## Summary
Advanced palindrome partitioning with pruning.

## Pattern
Backtracking + DP pruning.

## Approach
Use palindrome DP table to skip invalid cuts.

## Step-by-Step
1. Precompute pal[i][j].
2. Backtrack using pal table.

## Example
Input: "aab"
Output: [["a","a","b"],["aa","b"]]

## Code Skeleton (Java)
```java
List<List<String>> partition(String s) {
    // precompute pal, backtrack
    return new ArrayList<>();
}
```

## Complexity
- Time: O(2^n)
- Space: O(n^2)

## Diagram
```mermaid
flowchart TD
  A[pal table] --> B[backtrack]
```
