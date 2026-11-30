---
notion_page_id: 3f5db6aa-17a8-815b-886a-cdf994bf4f2e
---
# 114 - Maximum Sum with No More Than K Items

## Summary
Pick at most `K` items to maximize total value under weight `W` (0/1 items).

## DP State
`dp[w][k]` = max value with weight `w` using at most `k` items.

## Transition
For each item:
`dp[w][k] = max(dp[w][k], val + dp[w-wt][k-1])`.

## Java Skeleton
```java
int maxValueAtMostK(int[] wt, int[] val, int W, int K) {
    int[][] dp = new int[W+1][K+1];
    for (int i = 0; i < wt.length; i++) {
        for (int w = W; w >= wt[i]; w--) {
            for (int k = K; k >= 1; k--) {
                dp[w][k] = Math.max(dp[w][k], val[i] + dp[w-wt[i]][k-1]);
            }
        }
    }
    int best = 0;
    for (int w = 0; w <= W; w++) {
        for (int k = 0; k <= K; k++) best = Math.max(best, dp[w][k]);
    }
    return best;
}
```

## Complexity
Time: `O(n*W*K)`
Space: `O(W*K)`

## Diagram
```mermaid
flowchart TD
  A[at most k] --> B[0/1 updates]
```
