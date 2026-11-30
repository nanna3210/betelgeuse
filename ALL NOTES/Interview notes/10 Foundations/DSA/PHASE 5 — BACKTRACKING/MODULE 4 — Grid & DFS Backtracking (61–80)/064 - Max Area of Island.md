---
notion_page_id: 3f5db6aa-17a8-811a-b349-def05ad07160
---
# 064 - Max Area of Island

## Summary
Find the largest area of connected 1s in a grid.

## Pattern
DFS flood fill with counting.

## Approach
For each unvisited land, DFS and count size.

## Step-by-Step
1. Scan grid; on land, DFS count area.
2. Update max.

## Example
Input: grid
Output: max area

## Code Skeleton (Java)
```java
int maxAreaOfIsland(int[][] grid) {
    int max = 0;
    for (int i = 0; i < grid.length; i++)
        for (int j = 0; j < grid[0].length; j++)
            if (grid[i][j] == 1) max = Math.max(max, dfs(grid, i, j));
    return max;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[land] --> B[count area]
```
