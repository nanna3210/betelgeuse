---
notion_page_id: 3f5db6aa-17a8-8174-8720-c416a1066ddc
---
# 147 - Minimum Cost to Break a String

## Summary
Given cut positions on a string (like stick cutting), minimize total cost to break all.

## DP State
`dp[i][j]` = min cost to cut between cuts `i` and `j`.

## Transition
`dp[i][j] = min(dp[i][k] + dp[k][j] + (cuts[j]-cuts[i]))`

## Java Skeleton
```java
int minCostBreak(int n, int[] cuts) {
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
                dp[i][j] = Math.min(dp[i][j], dp[i][k] + dp[k][j] + (c[j]-c[i]));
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
  A[i..j] --> B[cut k]
  B --> C[min + length]
```
