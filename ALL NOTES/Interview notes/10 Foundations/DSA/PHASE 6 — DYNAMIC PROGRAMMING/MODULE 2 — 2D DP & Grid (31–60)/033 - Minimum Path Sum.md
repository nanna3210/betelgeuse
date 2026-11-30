---
notion_page_id: 3f5db6aa-17a8-8189-959b-e913e57fcba4
---
# 033 - Minimum Path Sum

## Summary
Find the minimum sum path from top-left to bottom-right moving Right or Down.

## DP State
`dp[r][c]` = minimum sum to reach `(r, c)`.

## Transition
`dp[r][c] = grid[r][c] + min(dp[r-1][c], dp[r][c-1])`

## Base
`dp[0][0] = grid[0][0]`. First row and column are cumulative sums.

## Steps
1. Build `dp` with first row/col cumulative sums.
2. Fill rest using transition.
3. Answer is `dp[m-1][n-1]`.

## Example
Grid:
```
1 3 1
1 5 1
4 2 1
```
Answer = 7 (1→3→1→1→1).

## Dry Run
`dp`:
```
1 4 5
2 7 6
6 8 7
```

## Java Skeleton
```java
int minPathSum(int[][] grid) {
    int m = grid.length, n = grid[0].length;
    int[][] dp = new int[m][n];
    dp[0][0] = grid[0][0];
    for (int c = 1; c < n; c++) dp[0][c] = dp[0][c-1] + grid[0][c];
    for (int r = 1; r < m; r++) dp[r][0] = dp[r-1][0] + grid[r][0];
    for (int r = 1; r < m; r++) {
        for (int c = 1; c < n; c++) {
            dp[r][c] = grid[r][c] + Math.min(dp[r-1][c], dp[r][c-1]);
        }
    }
    return dp[m-1][n-1];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart LR
  A[dp[r-1][c]] --> C[min + grid[r][c]]
  B[dp[r][c-1]] --> C
```
