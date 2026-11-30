---
notion_page_id: 3f5db6aa-17a8-81ca-8c1c-e9ff01d5562d
---
# 061 - Number of Islands

## Summary
Count the number of islands (connected 1s) in a grid.

## Pattern
DFS/BFS flood fill.

## Approach
For each unvisited land cell, DFS and mark all connected land.

## Step-by-Step
1. Scan grid.
2. When you see '1', increment count and DFS to mark.
3. Continue.

## Example
Input:
1 1 0
0 1 0
1 0 1
Output: 3

## Code Skeleton (Java)
```java
int numIslands(char[][] grid) {
    int count = 0;
    for (int i = 0; i < grid.length; i++) {
        for (int j = 0; j < grid[0].length; j++) {
            if (grid[i][j] == '1') {
                count++;
                dfs(grid, i, j);
            }
        }
    }
    return count;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[Land cell] --> B[DFS flood]
```
