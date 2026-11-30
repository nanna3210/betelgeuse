---
notion_page_id: 3f5db6aa-17a8-8138-b17a-d76932bca7f8
---
# 064 - Edit Distance

## Summary
Minimum number of operations (insert, delete, replace) to convert string `a` to `b`.

## DP State
`dp[i][j]` = edit distance between `a[0..i-1]` and `b[0..j-1]`.

## Transition
If `a[i-1] == b[j-1]`: `dp[i][j] = dp[i-1][j-1]`
Else:
`dp[i][j] = 1 + min(dp[i-1][j] (delete), dp[i][j-1] (insert), dp[i-1][j-1] (replace))`

## Base
`dp[i][0] = i`, `dp[0][j] = j`.

## Example
`a = "horse"`, `b = "ros"` → 3.

## Java Skeleton
```java
int minDistance(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 0; i <= m; i++) dp[i][0] = i;
    for (int j = 0; j <= n; j++) dp[0][j] = j;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = dp[i-1][j-1];
            else {
                dp[i][j] = 1 + Math.min(dp[i-1][j], Math.min(dp[i][j-1], dp[i-1][j-1]));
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
  A[chars equal?] -->|Yes| B[dp[i-1][j-1]]
  A -->|No| C[1 + min(delete, insert, replace)]
```
