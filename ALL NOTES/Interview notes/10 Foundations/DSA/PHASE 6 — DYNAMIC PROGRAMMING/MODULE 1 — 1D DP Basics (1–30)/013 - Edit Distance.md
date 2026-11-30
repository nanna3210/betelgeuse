---
notion_page_id: 3f5db6aa-17a8-8117-97af-e2c26a8ce9fb
---
# 013 - Edit Distance

## Summary
Compute minimum operations to convert word1 to word2.

## Pattern
2D DP (edit operations).

## Approach
dp[i][j] = min operations to convert first i chars to first j chars.

## Step-by-Step
1. dp[i][0]=i, dp[0][j]=j.
2. If chars equal, dp[i][j]=dp[i-1][j-1].
3. Else 1 + min(insert, delete, replace).

## Example
Input: "horse", "ros"
Output: 3

## Code Skeleton (Java)
```java
int minDistance(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 0; i <= m; i++) dp[i][0] = i;
    for (int j = 0; j <= n; j++) dp[0][j] = j;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = dp[i-1][j-1];
            else dp[i][j] = 1 + Math.min(dp[i-1][j-1], Math.min(dp[i-1][j], dp[i][j-1]));
        }
    }
    return dp[m][n];
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart LR
  A[dp[i][j]] --> B[min insert/delete/replace]
```
