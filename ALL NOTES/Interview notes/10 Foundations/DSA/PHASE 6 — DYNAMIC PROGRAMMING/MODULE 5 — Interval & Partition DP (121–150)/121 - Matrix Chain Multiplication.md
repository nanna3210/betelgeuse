---
notion_page_id: 3f5db6aa-17a8-8122-b34e-dba9210b573f
---
# 121 - Matrix Chain Multiplication

## Summary
Given dimensions of matrices, find the minimum number of scalar multiplications needed to multiply the chain.

## DP State
`dp[i][j]` = minimum cost to multiply matrices `i..j`.

## Transition
For all split points `k` between `i` and `j`:
`dp[i][j] = min(dp[i][k] + dp[k+1][j] + dims[i-1]*dims[k]*dims[j])`

## Base
`dp[i][i] = 0`.

## Fill Order
Length from 2 to n.

## Java Skeleton
```java
int matrixChain(int[] dims) {
    int n = dims.length - 1;
    int[][] dp = new int[n+1][n+1];
    for (int len = 2; len <= n; len++) {
        for (int i = 1; i + len - 1 <= n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++) {
                int cost = dp[i][k] + dp[k+1][j] + dims[i-1]*dims[k]*dims[j];
                dp[i][j] = Math.min(dp[i][j], cost);
            }
        }
    }
    return dp[1][n];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[try split k]
  B --> C[min cost]
```
