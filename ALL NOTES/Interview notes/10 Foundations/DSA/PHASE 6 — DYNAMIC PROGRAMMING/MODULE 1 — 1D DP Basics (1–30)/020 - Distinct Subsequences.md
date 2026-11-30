---
notion_page_id: 3f5db6aa-17a8-81e9-8565-dab8ee8d79f9
---
# 020 - Distinct Subsequences

## Summary
Count how many distinct subsequences of s equal t.

## Pattern
2D DP counting.

## Approach
dp[i][j] = # ways to form t[0..j) from s[0..i).

## Step-by-Step
1. dp[i][0]=1 (empty t).
2. If s[i-1]==t[j-1], dp[i][j]=dp[i-1][j-1]+dp[i-1][j].
3. Else dp[i][j]=dp[i-1][j].

## Example
Input: s="rabbbit", t="rabbit"
Output: 3

## Code Skeleton (Java)
```java
int numDistinct(String s, String t) {
    int m = s.length(), n = t.length();
    long[][] dp = new long[m+1][n+1];
    for (int i = 0; i <= m; i++) dp[i][0] = 1;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (s.charAt(i-1) == t.charAt(j-1)) dp[i][j] = dp[i-1][j-1] + dp[i-1][j];
            else dp[i][j] = dp[i-1][j];
        }
    }
    return (int) dp[m][n];
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart LR
  A[match?] --> B[add ways]
```
