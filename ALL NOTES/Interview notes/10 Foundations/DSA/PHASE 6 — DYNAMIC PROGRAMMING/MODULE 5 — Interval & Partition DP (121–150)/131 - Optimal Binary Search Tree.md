---
notion_page_id: 3f5db6aa-17a8-81cd-a3de-cadb79b2933f
---
# 131 - Optimal Binary Search Tree

## Summary
Given sorted keys and access frequencies, build BST with minimum expected search cost.

## DP State
`dp[i][j]` = min cost for keys `i..j`.
`sum[i][j]` = sum of frequencies `i..j`.

## Transition
Choose root `r` in `[i..j]`:
`dp[i][j] = min(dp[i][r-1] + dp[r+1][j]) + sum[i][j]`

## Java Skeleton
```java
int optimalBST(int[] freq) {
    int n = freq.length;
    int[][] dp = new int[n][n];
    int[][] sum = new int[n][n];
    for (int i = 0; i < n; i++) {
        sum[i][i] = freq[i];
        for (int j = i+1; j < n; j++) sum[i][j] = sum[i][j-1] + freq[j];
    }
    for (int len = 1; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int r = i; r <= j; r++) {
                int left = (r > i) ? dp[i][r-1] : 0;
                int right = (r < j) ? dp[r+1][j] : 0;
                dp[i][j] = Math.min(dp[i][j], left + right + sum[i][j]);
            }
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[choose root r]
  B --> C[min cost + sum]
```
