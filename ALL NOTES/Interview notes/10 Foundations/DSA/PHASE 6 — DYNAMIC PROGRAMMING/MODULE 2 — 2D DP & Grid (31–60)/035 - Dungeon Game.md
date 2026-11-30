---
notion_page_id: 3f5db6aa-17a8-81e0-b12e-dcfc93afeca6
---
# 035 - Dungeon Game

## Summary
Find the minimum initial health to survive from top-left to bottom-right. You can move Right or Down. Health must stay >= 1.

## Key Idea
Work backwards. At each cell, compute the minimum health needed when entering it.

## DP State
`dp[r][c]` = minimum health needed before entering `(r, c)`.

## Transition
`need = min(dp[r+1][c], dp[r][c+1]) - grid[r][c]`
`dp[r][c] = max(1, need)`

## Base
At the princess cell (bottom-right):
`dp[m-1][n-1] = max(1, 1 - grid[m-1][n-1])`

## Steps
1. Create `dp` with size `m x n`.
2. Fill from bottom-right to top-left.
3. Answer is `dp[0][0]`.

## Example
Grid:
```
-2 -3  3
-5 -10 1
10 30 -5
```
Answer = 7.

## Java Skeleton
```java
int calculateMinimumHP(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    for (int r = m-1; r >= 0; r--) {
        for (int c = n-1; c >= 0; c--) {
            if (r == m-1 && c == n-1) {
                dp[r][c] = Math.max(1, 1 - grid[r][c]);
            } else {
                int down = (r+1 < m) ? dp[r+1][c] : Integer.MAX_VALUE;
                int right = (c+1 < n) ? dp[r][c+1] : Integer.MAX_VALUE;
                int need = Math.min(down, right) - grid[r][c];
                dp[r][c] = Math.max(1, need);
            }
        }
    }
    return dp[0][0];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart LR
  A[dp[r+1][c]] --> C[min - grid[r][c]]
  B[dp[r][c+1]] --> C
  C --> D[max(1, need)]
```
