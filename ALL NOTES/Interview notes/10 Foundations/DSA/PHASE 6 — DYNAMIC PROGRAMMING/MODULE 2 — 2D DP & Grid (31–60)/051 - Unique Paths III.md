---
notion_page_id: 3f5db6aa-17a8-8151-b516-df9546014a48
---
# 051 - Unique Paths III

## Summary
Count paths that start at `1`, end at `2`, and visit every non-obstacle square exactly once. Moves are 4-directional.

## Key Idea
Backtracking over all paths, track remaining cells to visit.

## State
`(r, c, remain)` where `remain` is number of non-obstacle cells left to visit (including current).

## Steps
1. Count total empty cells + start.
2. DFS from start.
3. When reach end, path is valid if `remain == 1`.

## Java Skeleton
```java
int uniquePathsIII(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int sr = 0, sc = 0, remain = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            if (grid[r][c] != -1) remain++;
            if (grid[r][c] == 1) { sr = r; sc = c; }
        }
    }
    return dfs(grid, sr, sc, remain);
}

int dfs(int[][] g, int r, int c, int remain) {
    int m = g.length, n = g[0].length;
    if (r < 0 || r >= m || c < 0 || c >= n || g[r][c] == -1) return 0;
    if (g[r][c] == 2) return (remain == 1) ? 1 : 0;

    int temp = g[r][c];
    g[r][c] = -1; // mark visited
    int total = dfs(g, r+1, c, remain-1) + dfs(g, r-1, c, remain-1)
              + dfs(g, r, c+1, remain-1) + dfs(g, r, c-1, remain-1);
    g[r][c] = temp;
    return total;
}
```

## Complexity
Exponential in number of empty cells.

## Diagram
```mermaid
flowchart TD
  A[Start] --> B[DFS 4 dirs]
  B --> C[Reach end?]
  C --> D[remain == 1]
```
