---
notion_page_id: 3f5db6aa-17a8-81ea-8329-ec1b3a75eb97
---
# 037 - Longest Increasing Path in Matrix

## Summary
Find the longest path where each next cell is strictly larger (move in 4 directions).

## Key Idea
This is a DAG if we direct edges from lower to higher. Use DFS + memoization.

## DP State
`dp[r][c]` = longest increasing path starting at `(r, c)`.

## Transition
`dp[r][c] = 1 + max(dp[nr][nc])` for all neighbors with greater value.

## Steps
1. For each cell, run DFS if not computed.
2. DFS explores higher neighbors and caches result.
3. Track global maximum.

## Example
Matrix:
```
9 9 4
6 6 8
2 1 1
```
Answer = 4 (1→2→6→9).

## Java Skeleton
```java
int longestIncreasingPath(int[][] matrix) {
    int m = matrix.length, n = matrix[0].length;
    int[][] memo = new int[m][n];
    int best = 0;
    for (int r = 0; r < m; r++) {
        for (int c = 0; c < n; c++) {
            best = Math.max(best, dfs(matrix, r, c, memo));
        }
    }
    return best;
}

int dfs(int[][] a, int r, int c, int[][] memo) {
    if (memo[r][c] != 0) return memo[r][c];
    int m = a.length, n = a[0].length;
    int best = 1;
    int[][] dirs = {{1,0},{-1,0},{0,1},{0,-1}};
    for (int[] d : dirs) {
        int nr = r + d[0], nc = c + d[1];
        if (nr >= 0 && nr < m && nc >= 0 && nc < n && a[nr][nc] > a[r][c]) {
            best = Math.max(best, 1 + dfs(a, nr, nc, memo));
        }
    }
    memo[r][c] = best;
    return best;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart LR
  A[cell] --> B[DFS higher neighbors]
  B --> C[memoize]
  C --> D[return length]
```
