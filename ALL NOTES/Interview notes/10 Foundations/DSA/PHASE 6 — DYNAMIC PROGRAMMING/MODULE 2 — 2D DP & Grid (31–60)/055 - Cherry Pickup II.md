---
notion_page_id: 3f5db6aa-17a8-81ba-bf03-cf1ab086a207
---
# 055 - Cherry Pickup II

## Summary
Two robots start at top row, columns 0 and n-1, move down each row (down-left, down, down-right). Maximize total cherries.

## DP State
`dp[row][c1][c2]` = max cherries from row to bottom when robot1 at `c1` and robot2 at `c2`.

## Transition
From `(c1,c2)`, both move to `c1+d1`, `c2+d2` with `d1,d2 in {-1,0,1}`.

## Steps
1. Use recursion + memo or bottom-up from last row.
2. Add cherries from both cells (avoid double count if same cell).

## Java Skeleton
```java
int cherryPickupII(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    Integer[][][] memo = new Integer[m][n][n];
    return dfs(grid, 0, 0, n-1, memo);
}

int dfs(int[][] g, int r, int c1, int c2, Integer[][][] memo) {
    int m = g.length, n = g[0].length;
    if (c1 < 0 || c1 >= n || c2 < 0 || c2 >= n) return Integer.MIN_VALUE;
    if (r == m) return 0;
    if (memo[r][c1][c2] != null) return memo[r][c1][c2];

    int cherries = g[r][c1];
    if (c1 != c2) cherries += g[r][c2];

    int best = Integer.MIN_VALUE;
    for (int d1 = -1; d1 <= 1; d1++) {
        for (int d2 = -1; d2 <= 1; d2++) {
            best = Math.max(best, dfs(g, r+1, c1+d1, c2+d2, memo));
        }
    }
    return memo[r][c1][c2] = cherries + best;
}
```

## Complexity
Time: `O(m*n*n*9)`
Space: `O(m*n*n)`

## Diagram
```mermaid
flowchart TD
  A[c1,c2] --> B[9 move pairs]
  B --> C[max + cherries]
```
