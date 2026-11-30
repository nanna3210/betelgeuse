---
notion_page_id: 3f5db6aa-17a8-81cd-bf53-da6ac87946aa
---
# 068 - Shortest Common Supersequence

## Summary
Find the shortest string that contains both `s1` and `s2` as subsequences.

## Key Idea
Use LCS to build SCS. If LCS is known, length is `m + n - LCS`.

## Build SCS
Walk through `s1` and `s2` using LCS table:
- If chars equal, add once and move both.
- Else move in the direction of larger LCS and add that char.

## Java Skeleton
```java
String shortestCommonSupersequence(String a, String b) {
    int m = a.length(), n = b.length();
    int[][] dp = new int[m+1][n+1];
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (a.charAt(i-1) == b.charAt(j-1)) dp[i][j] = dp[i-1][j-1] + 1;
            else dp[i][j] = Math.max(dp[i-1][j], dp[i][j-1]);
        }
    }

    StringBuilder sb = new StringBuilder();
    int i = m, j = n;
    while (i > 0 && j > 0) {
        if (a.charAt(i-1) == b.charAt(j-1)) {
            sb.append(a.charAt(i-1));
            i--; j--;
        } else if (dp[i-1][j] >= dp[i][j-1]) {
            sb.append(a.charAt(i-1));
            i--;
        } else {
            sb.append(b.charAt(j-1));
            j--;
        }
    }
    while (i > 0) sb.append(a.charAt(i-1--));
    while (j > 0) sb.append(b.charAt(j-1--));
    return sb.reverse().toString();
}
```

## Complexity
Time: `O(m*n)`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[LCS table] --> B[reconstruct SCS]
```
