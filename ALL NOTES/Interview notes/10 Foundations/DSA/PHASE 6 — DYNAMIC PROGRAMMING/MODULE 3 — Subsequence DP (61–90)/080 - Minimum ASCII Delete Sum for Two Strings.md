---
notion_page_id: 3f5db6aa-17a8-812f-97e4-df72d0e917cf
---
# 080 - Minimum ASCII Delete Sum for Two Strings

## Summary
Delete characters from both strings to make them equal, minimizing total ASCII sum of deleted chars.

## DP State
`dp[i][j]` = minimum delete sum to make `s1[0..i-1]` and `s2[0..j-1]` equal.

## Transition
If `s1[i-1] == s2[j-1]`:
`dp[i][j] = dp[i-1][j-1]`
Else:
`dp[i][j] = min(dp[i-1][j] + ascii(s1[i-1]), dp[i][j-1] + ascii(s2[j-1]))`

## Base
`dp[i][0]` = sum of ASCII of `s1[0..i-1]`, similarly for `dp[0][j]`.

## Java Skeleton
```java
int minimumDeleteSum(String s1, String s2) {
    int m = s1.length(), n = s2.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) dp[i][0] = dp[i-1][0] + s1.charAt(i-1);
    for (int j = 1; j <= n; j++) dp[0][j] = dp[0][j-1] + s2.charAt(j-1);
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (s1.charAt(i-1) == s2.charAt(j-1)) dp[i][j] = dp[i-1][j-1];
            else dp[i][j] = Math.min(dp[i-1][j] + s1.charAt(i-1), dp[i][j-1] + s2.charAt(j-1));
        }
    }
    return dp[m][n];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[match?] -->|Yes| B[dp[i-1][j-1]]
  A -->|No| C[min(delete from s1, delete from s2)]
```
