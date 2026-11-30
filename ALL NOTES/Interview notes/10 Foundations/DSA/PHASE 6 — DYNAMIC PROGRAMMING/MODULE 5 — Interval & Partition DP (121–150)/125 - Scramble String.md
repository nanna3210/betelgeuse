---
notion_page_id: 3f5db6aa-17a8-81f8-a74e-fb23cd826590
---
# 125 - Scramble String

## Summary
Check if one string is a scrambled version of another using recursive partitioning.

## DP State
`dp[i][j][len]` = true if `s1.substr(i,len)` is scramble of `s2.substr(j,len)`.

## Transition
Try split `k` from 1..len-1:
- No swap: `dp[i][j][k] && dp[i+k][j+k][len-k]`
- Swap: `dp[i][j+len-k][k] && dp[i+k][j][len-k]`

## Java Skeleton
```java
boolean isScramble(String s1, String s2) {
    int n = s1.length();
    if (n != s2.length()) return false;
    boolean[][][] dp = new boolean[n][n][n+1];
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < n; j++) {
            dp[i][j][1] = s1.charAt(i) == s2.charAt(j);
        }
    }
    for (int len = 2; len <= n; len++) {
        for (int i = 0; i + len <= n; i++) {
            for (int j = 0; j + len <= n; j++) {
                for (int k = 1; k < len; k++) {
                    if ((dp[i][j][k] && dp[i+k][j+k][len-k]) ||
                        (dp[i][j+len-k][k] && dp[i+k][j][len-k])) {
                        dp[i][j][len] = true;
                        break;
                    }
                }
            }
        }
    }
    return dp[0][0][n];
}
```

## Complexity
Time: `O(n^4)`
Space: `O(n^3)`

## Diagram
```mermaid
flowchart TD
  A[split k] --> B[no swap]
  A --> C[swap]
  B --> D[true if both parts true]
  C --> D
```
