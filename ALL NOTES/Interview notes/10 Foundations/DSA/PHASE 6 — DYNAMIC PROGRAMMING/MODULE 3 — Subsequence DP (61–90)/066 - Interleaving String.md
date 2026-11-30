---
notion_page_id: 3f5db6aa-17a8-8172-9039-f05f054e259f
---
# 066 - Interleaving String

## Summary
Check if `s3` is formed by interleaving `s1` and `s2` while preserving order in each.

## DP State
`dp[i][j]` = true if `s3[0..i+j-1]` can be formed by `s1[0..i-1]` and `s2[0..j-1]`.

## Transition
`dp[i][j] = (dp[i-1][j] && s1[i-1] == s3[i+j-1]) || (dp[i][j-1] && s2[j-1] == s3[i+j-1])`

## Base
`dp[0][0] = true`.

## Example
`s1 = "ab"`, `s2 = "cd"`, `s3 = "acbd"` → true.

## Java Skeleton
```java
boolean isInterleave(String s1, String s2, String s3) {
    int m = s1.length(), n = s2.length();
    if (m + n != s3.length()) return false;
    boolean[][] dp = new boolean[m+1][n+1];
    dp[0][0] = true;
    for (int i = 1; i <= m; i++) dp[i][0] = dp[i-1][0] && s1.charAt(i-1) == s3.charAt(i-1);
    for (int j = 1; j <= n; j++) dp[0][j] = dp[0][j-1] && s2.charAt(j-1) == s3.charAt(j-1);
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            char ch = s3.charAt(i+j-1);
            dp[i][j] = (dp[i-1][j] && s1.charAt(i-1) == ch) || (dp[i][j-1] && s2.charAt(j-1) == ch);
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
  A[from s1] --> C[dp[i][j]]
  B[from s2] --> C
```
