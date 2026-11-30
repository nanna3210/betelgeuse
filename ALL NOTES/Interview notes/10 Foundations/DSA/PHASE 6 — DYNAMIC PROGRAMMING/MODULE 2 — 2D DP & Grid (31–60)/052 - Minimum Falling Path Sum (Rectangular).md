---
notion_page_id: 3f5db6aa-17a8-819b-bcf9-d0cd3682082b
---
# 052 - Minimum Falling Path Sum (Rectangular)

## Summary
Minimum falling path for a rectangular matrix (not necessarily square). Move to row+1 and column c-1/c/c+1.

## DP State
`dp[r][c]` = minimum sum to reach `(r,c)`.

## Transition
`dp[r][c] = matrix[r][c] + min(dp[r-1][c-1], dp[r-1][c], dp[r-1][c+1])`

## Base
`dp[0][c] = matrix[0][c]`

## Java Skeleton
```java
int minFallingPathRect(int[][] a) {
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
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[c-1] --> D[min]
  B[c] --> D
  C[c+1] --> D
```
