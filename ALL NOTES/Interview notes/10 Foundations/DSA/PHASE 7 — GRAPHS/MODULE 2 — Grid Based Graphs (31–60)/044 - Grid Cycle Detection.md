---
notion_page_id: 3f5db6aa-17a8-8186-bc25-dada65617cad
---
# 044 - Grid Cycle Detection

## Summary
Detect if a grid contains a cycle of same characters.

## Core Idea
DFS with parent tracking to detect a cycle of same letter.

## Java Skeleton
```java
boolean containsCycle(char[][] grid) {
    int m = grid.length, n = grid[0].length;
    boolean[][] vis = new boolean[m][n];
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (!vis[r][c] && dfs(grid, r, c, -1, -1, vis)) return true;
        }
    }
    return false;
}

boolean dfs(char[][] g, int r, int c, int pr, int pc, boolean[][] vis) {
    int m = g.length, n = g[0].length;
    vis[r][c] = true;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int[] d : dirs) {
        int nr = r+d[0], nc = c+d[1];
        if (nr<0||nr>=m||nc<0||nc>=n||g[nr][nc]!=g[r][c]) continue;
        if (!vis[nr][nc]) {
            if (dfs(g, nr, nc, r, c, vis)) return true;
        } else if (nr != pr || nc != pc) {
            return true;
        }
    }
    return false;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[same-char DFS] --> B[visited not parent?]
```
