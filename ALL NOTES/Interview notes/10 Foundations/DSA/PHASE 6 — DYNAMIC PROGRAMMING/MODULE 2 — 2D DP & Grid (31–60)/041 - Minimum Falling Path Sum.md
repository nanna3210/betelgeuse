---
notion_page_id: 3f5db6aa-17a8-8160-b02e-e7d90c02931d
---
# 041 - Minimum Falling Path Sum

## Summary
Find the minimum sum of a falling path from top row to bottom row. From cell `(r, c)` you can move to `(r+1, c-1)`, `(r+1, c)`, `(r+1, c+1)`.

## DP State
`dp[r][c]` = minimum sum to reach cell `(r, c)` from the top.

## Transition
`dp[r][c] = matrix[r][c] + min(dp[r-1][c-1], dp[r-1][c], dp[r-1][c+1])`
(only valid columns).

## Base
`dp[0][c] = matrix[0][c]`.

## Steps
1. Initialize first row.
2. For each row `r > 0`, compute `dp[r][c]` from row `r-1`.
3. Answer is min over `dp[m-1][c]`.

## Example
Matrix:
```
2 1 3
6 5 4
7 8 9
```
Answer = 13 (1→5→7).

## Java Skeleton
```java
int minFallingPathSum(int[][] a) {
    int m = a.length, n = a[0].length;
    int[][] dp = new int[m][n];
    for (int c = 0; c < n; c++) dp[0][c] = a[0][c];
    for (int r = 1; r < m; r++) {
        for (int c = 0; c < n; c++) {
            int best = dp[r-1][c];
            if (c > 0) best = Math.min(best, dp[r-1][c-1]);
            if (c+1 < n) best = Math.min(best, dp[r-1][c+1]);
            dp[r][c] = a[r][c] + best;
        }
    }
    int ans = Integer.MAX_VALUE;
    for (int c = 0; c < n; c++) ans = Math.min(ans, dp[m-1][c]);
    return ans;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)` (opt `O(n)`).

## Diagram
```mermaid
flowchart TD
  A[r-1,c-1] --> D[min]
  B[r-1,c] --> D
  C[r-1,c+1] --> D
  D --> E[add matrix[r][c]]
```
