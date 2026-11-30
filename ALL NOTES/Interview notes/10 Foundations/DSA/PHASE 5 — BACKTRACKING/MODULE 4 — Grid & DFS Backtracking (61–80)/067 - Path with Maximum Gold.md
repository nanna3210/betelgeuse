---
notion_page_id: 3f5db6aa-17a8-8105-9b99-fc915514eefa
---
# 067 - Path with Maximum Gold

## Summary
Collect maximum gold with backtracking without revisiting cells.

## Pattern
Backtracking grid DFS.

## Approach
Start from each gold cell and explore all paths.

## Step-by-Step
1. For each cell with gold, DFS.
2. Mark visited, collect, backtrack.

## Example
Input: grid
Output: max gold

## Code Skeleton (Java)
```java
int getMaximumGold(int[][] grid) {
    int best = 0;
    for (int i = 0; i < grid.length; i++)
        for (int j = 0; j < grid[0].length; j++)
            if (grid[i][j] > 0) best = Math.max(best, dfs(grid, i, j));
    return best;
}
```

## Complexity
- Time: Exponential
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[collect]
```
