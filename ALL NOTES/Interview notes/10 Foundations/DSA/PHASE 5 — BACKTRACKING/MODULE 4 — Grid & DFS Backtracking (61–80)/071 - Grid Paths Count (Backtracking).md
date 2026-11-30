---
notion_page_id: 3f5db6aa-17a8-8194-86e2-fd0d748a42a7
---
# 071 - Grid Paths Count (Backtracking)

## Summary
Count all paths from start to end in a grid with obstacles.

## Pattern
Backtracking / DFS.

## Approach
Move in allowed directions, avoid obstacles, backtrack.

## Step-by-Step
1. If at end, count 1.
2. Try moves (right/down) if valid.
3. Backtrack.

## Example
Input: grid with obstacles
Output: total paths

## Code Skeleton (Java)
```java
int countPaths(int[][] grid, int r, int c) {
    if (r == endR && c == endC) return 1;
    if (!valid(r, c)) return 0;
    return countPaths(grid, r + 1, c) + countPaths(grid, r, c + 1);
}
```

## Complexity
- Time: Exponential
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[move]
```
