---
notion_page_id: 3f5db6aa-17a8-81e8-a51d-c4e8f73780eb
---
# 141 - Minimum Cost to Split Array (DP)

## Summary
Split array into groups. Cost of a group is sum of elements. Minimize total cost where merging/splitting has extra overhead (classic interval DP variant).

## DP State
`dp[i][j]` = minimum cost to combine subarray `i..j`.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k+1][j] + sum(i..j))`

## Java Skeleton
```java
int minSplitCost(int[] arr) {
    int n = arr.length;
    int[] pre = new int[n+1];
    for (int i = 0; i < n; i++) pre[i+1] = pre[i] + arr[i];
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
  B --> C[add sum]
```
