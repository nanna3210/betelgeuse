---
notion_page_id: 3f5db6aa-17a8-8190-98fc-c1cdd445b6d7
---
# 127 - Minimum Cost Tree from Leaf Values

## Summary
Given leaf values, build a binary tree minimizing sum of non-leaf node values (each node = max of leaves in left/right).

## DP State
`dp[i][j]` = minimum cost to build tree from subarray `i..j`.
`max[i][j]` = maximum value in subarray `i..j`.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k+1][j] + max[i][k]*max[k+1][j])`

## Java Skeleton
```java
int mctFromLeafValues(int[] arr) {
    int n = arr.length;
    int[][] max = new int[n][n];
    for (int i = 0; i < n; i++) {
        int m = arr[i];
        for (int j = i; j < n; j++) {
            m = Math.max(m, arr[j]);
            max[i][j] = m;
        }
    }
    int[][] dp = new int[n][n];
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++) {
                dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k+1][j] + max[i][k]*max[k+1][j]);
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
  A[i..j] --> B[split k]
  B --> C[combine max products]
```
