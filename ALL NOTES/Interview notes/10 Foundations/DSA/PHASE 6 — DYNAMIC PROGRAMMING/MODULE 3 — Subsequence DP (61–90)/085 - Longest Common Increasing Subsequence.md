---
notion_page_id: 3f5db6aa-17a8-8185-abab-fd9d398fd9f3
---
# 085 - Longest Common Increasing Subsequence

## Summary
Find the longest subsequence that is common to both arrays and strictly increasing.

## DP State
`dp[j]` = length of LCIS ending at `b[j]` when scanning `a`.

## Transition
For each `a[i]`:
- Maintain `best` = max dp value for `b[k] < a[i]`.
- If `a[i] == b[j]`, update `dp[j] = best + 1`.

## Java Skeleton
```java
int lcis(int[] a, int[] b) {
    int m = a.length, n = b.length;
    int[] dp = new int[n];
    int ans = 0;
    for (int i = 0; i < m; i++) {
        int best = 0;
        for (int j = 0; j < n; j++) {
            if (a[i] > b[j]) {
                best = Math.max(best, dp[j]);
            } else if (a[i] == b[j]) {
                dp[j] = Math.max(dp[j], best + 1);
                ans = Math.max(ans, dp[j]);
            }
        }
    }
    return ans;
}
```

## Complexity
Time: `O(m*n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[a[i]] --> B[scan b[j]]
  B --> C[best for b[j] < a[i]]
  B --> D[if equal, dp[j]=best+1]
```
