---
notion_page_id: 3f5db6aa-17a8-8192-904c-e916c118c17b
---
# 065 - Distinct Subsequences

## Summary
Count how many distinct subsequences of string `s` equal string `t`.

## DP State
`dp[i][j]` = number of ways `s[0..i-1]` forms `t[0..j-1]`.

## Transition
If `s[i-1] == t[j-1]`:
`dp[i][j] = dp[i-1][j-1] + dp[i-1][j]`
Else:
`dp[i][j] = dp[i-1][j]`

## Base
`dp[i][0] = 1` (empty `t` can always be formed).
`dp[0][j>0] = 0`.

## Example
`s = "rabbbit"`, `t = "rabbit"` → 3.

## Java Skeleton
```java
long numDistinct(String s, String t) {
    int m = s.length(), n = t.length();
    long[][] dp = new long[m+1][n+1];
    for (int i = 0; i <= m; i++) dp[i][0] = 1;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            dp[i][j] = dp[i-1][j];
            if (s.charAt(i-1) == t.charAt(j-1)) {
                dp[i][j] += dp[i-1][j-1];
            }
        }
    }
    return dp[m][n];
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)` (opt `O(n)`).

## Diagram
```mermaid
flowchart TD
  A[match?] -->|Yes| B[dp[i-1][j-1] + dp[i-1][j]]
  A -->|No| C[dp[i-1][j]]
```
