---
notion_page_id: 3f5db6aa-17a8-81c3-81f5-d2c58233ad65
---
# 081 - Longest Common Subsequence of 3 Strings

## Summary
Given three strings, find the length of their longest common subsequence.

## DP State
`dp[i][j][k]` = LCS length of `a[0..i-1]`, `b[0..j-1]`, `c[0..k-1]`.

## Transition
If all three chars match:
`dp[i][j][k] = dp[i-1][j-1][k-1] + 1`
Else:
`dp[i][j][k] = max(dp[i-1][j][k], dp[i][j-1][k], dp[i][j][k-1])`

## Base
Any index = 0 → value 0.

## Java Skeleton
```java
int lcs3(String a, String b, String c) {
    int x = a.length(), y = b.length(), z = c.length();
    int[][][] dp = new int[x+1][y+1][z+1];
    for (int i = 1; i <= x; i++) {
        for (int j = 1; j <= y; j++) {
            for (int k = 1; k <= z; k++) {
                if (a.charAt(i-1) == b.charAt(j-1) && a.charAt(i-1) == c.charAt(k-1)) {
                    dp[i][j][k] = dp[i-1][j-1][k-1] + 1;
                } else {
                    dp[i][j][k] = Math.max(dp[i-1][j][k], Math.max(dp[i][j-1][k], dp[i][j][k-1]));
                }
            }
        }
    }
    return dp[x][y][z];
}
```

## Complexity
Time: `O(x*y*z)`
Space: `O(x*y*z)`

## Diagram
```mermaid
flowchart TD
  A[match all?] -->|Yes| B[dp[i-1][j-1][k-1] + 1]
  A -->|No| C[max of 3]
```
