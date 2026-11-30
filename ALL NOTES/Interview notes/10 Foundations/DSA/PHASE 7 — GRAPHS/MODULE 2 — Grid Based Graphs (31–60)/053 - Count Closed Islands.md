---
notion_page_id: 3f5db6aa-17a8-8163-b1cd-cedc88be1e03
---
# 053 - Count Closed Islands

## Summary
Count islands that do NOT touch the boundary.

## Core Idea
Flood-fill boundary-connected land to water, then count remaining islands.

## Java Skeleton
```java
int closedIslands(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    for (int r = 0; r < m; r++) { dfs(grid, r, 0); dfs(grid, r, n-1); }
    for (int c = 0; c < n; c++) { dfs(grid, 0, c); dfs(grid, m-1, c); }
    int count = 0;
    for (int r = 0; r < m; r++) for (int c = 0; c < n; c++) {
        if (grid[r][c] == 1) { count++; dfs(grid, r, c); }
    }
    return count;
}

void dfs(int[][] g, int r, int c) {
    int m=g.length, n=g[0].length;
    if (r<0||r>=m||c<0||c>=n||g[r][c]==0) return;
    g[r][c]=0;
    dfs(g,r+1,c); dfs(g,r-1,c); dfs(g,r,c+1); dfs(g,r,c-1);
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[boundary land] --> B[remove]
  B --> C[count remaining]
```
