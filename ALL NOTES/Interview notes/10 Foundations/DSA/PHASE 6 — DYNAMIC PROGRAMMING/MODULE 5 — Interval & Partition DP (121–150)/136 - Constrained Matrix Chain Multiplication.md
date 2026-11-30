---
notion_page_id: 3f5db6aa-17a8-8156-80da-db38749e4e7d
---
# 136 - Minimum Cost to Multiply Chains with Constraints

## Summary
Variant of matrix chain where some splits are not allowed (e.g., must keep certain subchains together).

## Approach
Use matrix chain DP but skip forbidden split points.

## DP State
`dp[i][j]` = min cost for chain `i..j`.

## Transition
Only consider allowed `k` values.

## Java Skeleton
```java
int constrainedMCM(int[] dims, boolean[][] allowedSplit) {
    int n = dims.length - 1;
    int[][] dp = new int[n+1][n+1];
    for (int len = 2; len <= n; len++) {
        for (int i = 1; i + len - 1 <= n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i; k < j; k++) {
                if (!allowedSplit[i][k]) continue;
                int cost = dp[i][k] + dp[k+1][j] + dims[i-1]*dims[k]*dims[j];
                dp[i][j] = Math.min(dp[i][j], cost);
            }
        }
    }
    return dp[1][n];
}
```

## Complexity
Time: `O(n^3)` worst case.
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[skip forbidden splits]
  B --> C[min]
```
