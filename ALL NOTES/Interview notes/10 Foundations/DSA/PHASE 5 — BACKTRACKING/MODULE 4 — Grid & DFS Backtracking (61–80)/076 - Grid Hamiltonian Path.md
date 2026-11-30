---
notion_page_id: 3f5db6aa-17a8-81f5-b548-f8db07970181
---
# 076 - Grid Hamiltonian Path

## Summary
Find a path visiting every cell exactly once.

## Pattern
Backtracking with visited.

## Approach
DFS over grid, track visited count.

## Step-by-Step
1. Mark current cell.
2. Recurse to neighbors.
3. If all visited and at end, success.

## Example
Input: grid
Output: true/false

## Code Skeleton (Java)
```java
boolean hamiltonian(int r, int c, int visitedCount) {
    if (visitedCount == total) return true;
    // try moves
    return false;
}
```

## Complexity
- Time: Exponential
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[visit]
```
