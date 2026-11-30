---
notion_page_id: 3f5db6aa-17a8-81f7-ba7e-f127b1758a66
---
# 133 - Minimum Cost to Merge Intervals

## Summary
Given sorted intervals with merge cost equal to sum of lengths, find minimum cost to merge all into one.

## DP State
`dp[i][j]` = min cost to merge intervals `i..j`.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k+1][j] + cost(i..j))`
where `cost(i..j)` is total length/weight.

## Java Skeleton
```java
int minCostMerge(int[] w) {
    int n = w.length;
    int[] pre = new int[n+1];
    for (int i = 0; i < n; i++) pre[i+1] = pre[i] + w[i];
    int[][] dp = new int[n][n];
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++) {
                int cost = dp[i][k] + dp[k+1][j] + (pre[j+1] - pre[i]);
                dp[i][j] = Math.min(dp[i][j], cost);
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
  B --> C[add merge cost]
```
