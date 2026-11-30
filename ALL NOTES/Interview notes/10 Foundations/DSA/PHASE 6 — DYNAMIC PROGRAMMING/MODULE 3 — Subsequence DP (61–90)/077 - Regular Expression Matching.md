---
notion_page_id: 3f5db6aa-17a8-81ac-b0f7-fa77ba7ea71b
---
# 077 - Regular Expression Matching

## Summary
Implement regex matching with `.` and `*` where `*` means zero or more of previous element.

## DP State
`dp[i][j]` = true if `s[0..i-1]` matches `p[0..j-1]`.

## Transition
If `p[j-1]` is normal or `.`:
`dp[i][j] = dp[i-1][j-1] && match`.
If `p[j-1]` is `*`:
- Zero occurrence: `dp[i][j] = dp[i][j-2]`
- One or more: if `s[i-1]` matches `p[j-2]`, `dp[i][j] |= dp[i-1][j]`

## Java Skeleton
```java
boolean isMatch(String s, String p) {
    int m = s.length(), n = p.length();
    boolean[][] dp = new boolean[m+1][n+1];
    dp[0][0] = true;
    for (int j = 2; j <= n; j++) {
        if (p.charAt(j-1) == '*') dp[0][j] = dp[0][j-2];
    }
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            char pc = p.charAt(j-1);
            if (pc == '*') {
                dp[i][j] = dp[i][j-2];
                char prev = p.charAt(j-2);
                if (prev == '.' || prev == s.charAt(i-1)) dp[i][j] |= dp[i-1][j];
            } else {
                if (pc == '.' || pc == s.charAt(i-1)) dp[i][j] = dp[i-1][j-1];
            }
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
  A[normal/.] --> B[dp[i-1][j-1]]
  C[*] --> D[dp[i][j-2] or dp[i-1][j]]
```
