---
notion_page_id: 3f5db6aa-17a8-81a0-a48a-e9ed79b673d3
---
# 070 - Maze Solver

## Summary
Find a path through a maze from start to finish.

## Pattern
Backtracking / DFS.

## Approach
DFS with visited marking; stop when exit reached.

## Step-by-Step
1. Start DFS at entry.
2. If exit found, return true.
3. Explore neighbors, backtrack.

## Example
Input: maze grid
Output: path exists

## Code Skeleton (Java)
```java
boolean solveMaze(int[][] maze, int r, int c) {
    // dfs with boundaries
    return false;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[DFS]
```
