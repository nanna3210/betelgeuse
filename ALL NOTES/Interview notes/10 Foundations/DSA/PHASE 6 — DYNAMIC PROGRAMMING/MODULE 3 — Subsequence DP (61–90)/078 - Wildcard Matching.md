---
notion_page_id: 3f5db6aa-17a8-81dc-bd72-eeefe79ce2f0
---
# 078 - Wildcard Matching

## Summary
Match string with pattern containing `?` (any single char) and `*` (any sequence).

## DP State
`dp[i][j]` = true if `s[0..i-1]` matches `p[0..j-1]`.

## Transition
If `p[j-1] == '*'`:
`dp[i][j] = dp[i][j-1] || dp[i-1][j]`
If `p[j-1] == '?'` or matches char:
`dp[i][j] = dp[i-1][j-1]`

## Java Skeleton
```java
boolean isMatch(String s, String p) {
    int m = s.length(), n = p.length();
    boolean[][] dp = new boolean[m+1][n+1];
    dp[0][0] = true;
    for (int j = 1; j <= n; j++) {
        if (p.charAt(j-1) == '*') dp[0][j] = dp[0][j-1];
    }
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            char pc = p.charAt(j-1);
            if (pc == '*') dp[i][j] = dp[i][j-1] || dp[i-1][j];
            else if (pc == '?' || pc == s.charAt(i-1)) dp[i][j] = dp[i-1][j-1];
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
  A[*] --> B[dp[i][j-1] or dp[i-1][j]]
  C[? or match] --> D[dp[i-1][j-1]]
```
