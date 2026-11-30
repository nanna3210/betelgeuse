---
notion_page_id: 3f5db6aa-17a8-817e-b8d2-e64e00bca6ee
---
# 095 - Ones and Zeroes

## Summary
Given binary strings, pick maximum number of strings with at most `m` zeros and `n` ones.

## DP State
`dp[i][j]` = max strings using at most `i` zeros and `j` ones.

## Transition
For each string with `(z, o)`:
`dp[i][j] = max(dp[i][j], dp[i-z][j-o] + 1)` (iterate backward).

## Java Skeleton
```java
int findMaxForm(String[] strs, int m, int n) {
    int[][] dp = new int[m+1][n+1];
    for (String s : strs) {
        int z = 0, o = 0;
        for (char c : s.toCharArray()) if (c == '0') z++; else o++;
        for (int i = m; i >= z; i--) {
            for (int j = n; j >= o; j--) {
                dp[i][j] = Math.max(dp[i][j], dp[i-z][j-o] + 1);
            }
        }
    }
    return dp[m][n];
}
```

## Complexity
Time: `O(k*m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[string -> (z,o)] --> B[2D knapsack update]
```
