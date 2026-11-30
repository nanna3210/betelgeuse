---
notion_page_id: 3f5db6aa-17a8-8137-a5a9-e6ed4a08eea9
---
# 054 - Max Path Sum in Matrix (4-direction, no revisits)

## Summary
Find maximum sum path in a matrix moving 4 directions without revisiting cells. This is exponential; use backtracking or DP on DAG if values impose order.

## Key Idea
If grid has strictly increasing rule, can use DFS + memo. Otherwise, backtracking.

## Approach (Backtracking)
Use DFS with visited matrix to explore all paths. Track max sum.

## Java Skeleton
```java
int maxPathSum(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    boolean[][] vis = new boolean[m][n];
    int best = Integer.MIN_VALUE;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            best = Math.max(best, dfs(grid, r, c, vis));
        }
    }
    return best;
}

int dfs(int[][] g, int r, int c, boolean[][] vis) {
    int m = g.length, n = g[0].length;
    vis[r][c] = true;
    int best = 0;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int[] d : dirs) {
        int nr = r + d[0], nc = c + d[1];
        if (nr >= 0 && nr < m && nc >= 0 && nc < n && !vis[nr][nc]) {
            best = Math.max(best, dfs(g, nr, nc, vis));
        }
    }
    vis[r][c] = false;
    return g[r][c] + best;
}
```

## Complexity
Exponential in `m*n`.

## Diagram
```mermaid
flowchart TD
  A[cell] --> B[DFS 4 dirs]
  B --> C[track max sum]
```
