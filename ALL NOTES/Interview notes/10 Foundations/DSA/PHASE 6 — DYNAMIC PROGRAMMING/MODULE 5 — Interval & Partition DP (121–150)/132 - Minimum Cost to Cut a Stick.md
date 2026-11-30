---
notion_page_id: 3f5db6aa-17a8-81e8-8cf1-dbeffedc9a13
---
# 132 - Minimum Cost to Cut a Stick

## Summary
Given a stick of length `n` and cut positions, find minimum total cost. Each cut cost = current stick length.

## Key Idea
Interval DP like matrix chain. Add boundaries 0 and n.

## DP State
`dp[i][j]` = min cost to cut segment between cuts `i` and `j` (exclusive).

## Transition
`dp[i][j] = min(dp[i][k] + dp[k][j] + (cuts[j]-cuts[i]))` for all `k` between.

## Java Skeleton
```java
int minCost(int n, int[] cuts) {
    int m = cuts.length;
    int[] c = new int[m+2];
    c[0] = 0; c[m+1] = n;
    java.util.Arrays.sort(cuts);
    for (int i = 0; i < m; i++) c[i+1] = cuts[i];
    int[][] dp = new int[m+2][m+2];
    for (int len = 2; len <= m+1; len++) {
        for (int i = 0; i + len < m+2; i++) {
            int j = i + len;
            dp[i][j] = Integer.MAX_VALUE;
            for (int k = i+1; k < j; k++) {
                dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k][j] + (c[j] - c[i]));
            }
        }
    }
    return dp[0][m+1];
}
```

## Complexity
Time: `O(m^3)`
Space: `O(m^2)`

## Diagram
```mermaid
flowchart TD
  A[segment i..j] --> B[try cut k]
  B --> C[min + length]
```
