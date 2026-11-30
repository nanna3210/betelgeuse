---
notion_page_id: 3f5db6aa-17a8-8160-b923-c8baac829667
---
# 089 - Shortest Uncommon Subsequence

## Summary
Find the length of shortest subsequence of `s` that is not a subsequence of `t`.

## DP State
`dp[i][j]` = shortest length using `s[i..]` and `t[j..]`.

## Transition
Let `k` be first position in `t[j..]` where `t[k] == s[i]`.
- If no such `k`, answer is 1.
- Else `dp[i][j] = min(1 + dp[i+1][k+1], dp[i+1][j])`.

## Base
If `i == s.length`, return INF (impossible).
If `j == t.length`, return 1 (any char from s works).

## Java Skeleton
```java
int shortestUncommon(String s, String t) {
    int m = s.length(), n = t.length();
    int INF = 1000000;
    int[][] dp = new int[m+1][n+1];
    for (int i = 0; i <= m; i++) dp[i][n] = 1;
    for (int j = 0; j <= n; j++) dp[m][j] = INF;

    for (int i = m-1; i >= 0; i--) {
        for (int j = n-1; j >= 0; j--) {
            int k = j;
            while (k < n && t.charAt(k) != s.charAt(i)) k++;
            if (k == n) dp[i][j] = 1;
            else dp[i][j] = Math.min(1 + dp[i+1][k+1], dp[i+1][j]);
        }
    }
    return (dp[0][0] >= INF) ? -1 : dp[0][0];
}
```

## Complexity
Time: `O(m*n*n)` if naive search. Can be optimized with next-occurrence table.

## Diagram
```mermaid
flowchart TD
  A[find next match in t] --> B[min of take or skip]
```
