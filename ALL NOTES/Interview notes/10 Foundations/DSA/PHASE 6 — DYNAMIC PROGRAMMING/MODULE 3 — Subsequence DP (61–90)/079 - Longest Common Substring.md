---
notion_page_id: 3f5db6aa-17a8-81a1-b0de-e04545aafcaf
---
# 079 - Longest Common Substring

## Summary
Find the length of the longest common contiguous substring (not subsequence).

## DP State
`dp[i][j]` = length of common substring ending at `s1[i-1]` and `s2[j-1]`.

## Transition
If `s1[i-1] == s2[j-1]`:
`dp[i][j] = dp[i-1][j-1] + 1`
Else `dp[i][j] = 0`.

## Answer
Max of all `dp[i][j]`.

## Java Skeleton
```java
int longestCommonSubstring(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    int best = 0;
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) {
                dp[i][j] = dp[i-1][j-1] + 1;
                best = Math.max(best, dp[i][j]);
            }
        }
    }
    return best;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)` (opt `O(n)`).

## Diagram
```mermaid
flowchart TD
  A[match?] -->|Yes| B[dp[i-1][j-1] + 1]
  A -->|No| C[0]
```
