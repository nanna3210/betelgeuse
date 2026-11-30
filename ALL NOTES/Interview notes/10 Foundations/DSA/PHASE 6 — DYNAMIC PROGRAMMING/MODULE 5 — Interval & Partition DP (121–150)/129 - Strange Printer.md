---
notion_page_id: 3f5db6aa-17a8-81d8-9635-f104eddaa9f1
---
# 129 - Strange Printer

## Summary
A printer prints consecutive same chars in one turn and can overwrite. Find minimum turns to print string.

## DP State
`dp[i][j]` = min turns to print substring `s[i..j]`.

## Transition
Default: `dp[i][j] = dp[i+1][j] + 1`.
If `s[i] == s[k]`, then:
`dp[i][j] = min(dp[i][j], dp[i+1][k-1] + dp[k][j])`.

## Java Skeleton
```java
int strangePrinter(String s) {
    int n = s.length();
    int[][] dp = new int[n][n];
    for (int i = n-1; i >= 0; i--) {
        dp[i][i] = 1;
        for (int j = i+1; j < n; j++) {
            dp[i][j] = dp[i+1][j] + 1;
            for (int k = i+1; k <= j; k++) {
                if (s.charAt(i) == s.charAt(k)) {
                    int mid = (k == i+1) ? 0 : dp[i+1][k-1];
                    dp[i][j] = Math.min(dp[i][j], mid + dp[k][j]);
                }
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
  A[i..j] --> B[default = dp[i+1][j]+1]
  A --> C[merge equal chars]
```
