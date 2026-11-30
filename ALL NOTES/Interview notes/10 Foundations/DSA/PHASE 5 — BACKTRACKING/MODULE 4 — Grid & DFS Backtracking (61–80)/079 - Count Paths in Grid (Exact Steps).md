---
notion_page_id: 3f5db6aa-17a8-818c-be6c-d3f06983bb96
---
# 079 - Count Paths in Grid (Exact Steps)

## Summary
Count paths from start to end in exactly K steps.

## Pattern
Backtracking with step counter.

## Approach
DFS with remaining steps; prune when steps < 0.

## Step-by-Step
1. If steps==0 and at end, count.
2. Move to neighbors with steps-1.

## Example
Input: grid, K
Output: count

## Code Skeleton (Java)
```java
int countExact(int r, int c, int steps) {
    if (steps == 0) return atEnd(r,c) ? 1 : 0;
    int count = 0;
    // try moves with steps-1
    return count;
}
```

## Complexity
- Time: O(4^K)
- Space: O(K)

## Diagram
```mermaid
flowchart TD
  A[steps] --> B[recurse]
```
