---
notion_page_id: 3f5db6aa-17a8-8132-bdcb-e2a476632ad0
---
# 088 - Beautiful Arrangement II

## Summary
Construct an array with exactly k distinct differences.

## Pattern
Greedy / constructive (can be backtracking).

## Approach
Arrange low/high alternation to create k differences.

## Step-by-Step
1. Start from 1..n.
2. Alternate picking low/high for k differences.

## Example
Input: n=5, k=2
Output: [1,2,3,5,4]

## Code Skeleton (Java)
```java
int[] constructArray(int n, int k) {
    // constructive
    return new int[n];
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[low/high] --> B[build array]
```
