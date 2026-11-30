---
notion_page_id: 3f5db6aa-17a8-8142-bbc3-f77cad60e8ff
---
# 053 - Palindrome Partitioning II (Backtracking)

## Summary
Find minimum cuts to partition string into palindromes (backtracking view).

## Pattern
Backtracking + pruning.

## Approach
Try all palindrome cuts; track minimum.

## Step-by-Step
1. If idx == n, update min cuts.
2. For i from idx..n-1, if palindrome, recurse.

## Example
Input: "aab"
Output: 1

## Code Skeleton (Java)
```java
int minCutBacktrack(String s) {
    // backtracking with min tracking
    return 0;
}
```

## Complexity
- Time: Exponential
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[pal cut]
  B --> C[recurse]
```
