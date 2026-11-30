---
notion_page_id: 3f5db6aa-17a8-8126-b130-d129793447f0
---
# 094 - Palindrome Partitioning (Minimum Cuts)

## Summary
Find minimum cuts needed to partition into palindromes.

## Pattern
Backtracking + pruning.

## Approach
DFS all cuts, track min; prune with DP.

## Step-by-Step
1. Use palindrome table.
2. Try cuts and minimize.

## Example
Input: "aab"
Output: 1

## Code Skeleton (Java)
```java
int minCut(String s) {
    // DP/DFS
    return 0;
}
```

## Complexity
- Time: O(n^2)
- Space: O(n^2)

## Diagram
```mermaid
flowchart TD
  A[cut] --> B[min]
```
