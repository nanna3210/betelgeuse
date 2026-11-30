---
notion_page_id: 3f5db6aa-17a8-813f-b5bd-f483d7e24484
---
# 039 - Cherry Pickup (intro)

## Summary
Two people start at (0,0) and both move to (n-1,n-1) only Right or Down. Each collects cherries. A cell's cherries are collected once. Some cells are blocked (-1).

## Key Idea
Think of two walkers moving at the same time. At step `k`, positions satisfy `r1 + c1 = k` and `r2 + c2 = k`.

## DP State
`dp[r1][c1][r2]` = max cherries collected when walker1 is at `(r1,c1)` and walker2 is at `(r2,c2)`.
`c2` is derived: `c2 = r1 + c1 - r2`.

## Transition
From previous step, both walkers could come from top or left. Consider 4 combinations.
If any position is blocked, state is invalid.

## Steps
1. Use memoized DFS or bottom-up by steps `k`.
2. For each state, add cherries from both cells (avoid double count if same cell).
3. Return max; if negative, answer is 0.

## Java Skeleton
```java
int cherryPickup(int[][] grid) {
    int n = grid.length;
    Integer[][][] memo = new Integer[n][n][n];
    return Math.max(0, dfs(grid, 0, 0, 0, memo));
}

int dfs(int[][] g, int r1, int c1, int r2, Integer[][][] memo) {
    int n = g.length;
    int c2 = r1 + c1 - r2;
    if (r1 >= n || c1 >= n || r2 >= n || c2 >= n) return Integer.MIN_VALUE;
    if (g[r1][c1] == -1 || g[r2][c2] == -1) return Integer.MIN_VALUE;
    if (r1 == n-1 && c1 == n-1) return g[r1][c1];
    if (memo[r1][c1][r2] != null) return memo[r1][c1][r2];

    int best = Math.max(
        Math.max(dfs(g, r1+1, c1, r2+1, memo), dfs(g, r1, c1+1, r2, memo)),
        Math.max(dfs(g, r1+1, c1, r2, memo), dfs(g, r1, c1+1, r2+1, memo))
    );

    if (best == Integer.MIN_VALUE) return memo[r1][c1][r2] = best;

    int cherries = g[r1][c1];
    if (r1 != r2 || c1 != c2) cherries += g[r2][c2];
    return memo[r1][c1][r2] = cherries + best;
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^3)`

## Diagram
```mermaid
flowchart LR
  A[(r1,c1)] --> B[4 prev combos]
  C[(r2,c2)] --> B
  B --> D[add cherries]
```
