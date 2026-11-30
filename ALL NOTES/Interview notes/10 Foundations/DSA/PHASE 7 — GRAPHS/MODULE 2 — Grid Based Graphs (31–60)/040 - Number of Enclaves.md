---
notion_page_id: 3f5db6aa-17a8-8125-8342-ea5d5c454547
---
# 040 - Number of Enclaves

## Summary
Count land cells that cannot reach the boundary.

## Core Idea
Flood-fill from boundary land to remove reachable cells. Count remaining land.

## Java Skeleton
```java
int numEnclaves(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    for (int r = 0; r < m; r++) {
        if (grid[r][0] == 1) dfs(grid, r, 0);
        if (grid[r][n-1] == 1) dfs(grid, r, n-1);
    }
    for (int c = 0; c < n; c++) {
        if (grid[0][c] == 1) dfs(grid, 0, c);
        if (grid[m-1][c] == 1) dfs(grid, m-1, c);
    }
    int count = 0;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) if (grid[r][c] == 1) count++;
    return count;
}

void dfs(int[][] g, int r, int c) {
    int m = g.length, n = g[0].length;
    if (r<0||r>=m||c<0||c>=n||g[r][c]==0) return;
    g[r][c] = 0;
    dfs(g, r+1, c); dfs(g, r-1, c); dfs(g, r, c+1); dfs(g, r, c-1);
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[boundary land] --> B[flood fill]
  B --> C[count remaining]
```
