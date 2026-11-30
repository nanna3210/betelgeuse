---
notion_page_id: 3f5db6aa-17a8-81d9-acf3-c50f8bf5768e
---
# 124 - Merge Stones

## Summary
Given piles of stones, merge exactly `K` consecutive piles into one with cost equal to sum. Find min cost to merge into one pile.

## Key Idea
If `(n-1) % (K-1) != 0` impossible.
Use interval DP with `dp[i][j]` = min cost to merge i..j into as few piles as possible.

## Transition
Try splitting by `m` with step `K-1`:
`dp[i][j] = min(dp[i][m] + dp[m+1][j])`
If `(j-i) % (K-1) == 0`, add prefix sum for final merge.

## Java Skeleton
```java
int mergeStones(int[] stones, int K) {
    int n = stones.length;
    if ((n-1) % (K-1) != 0) return -1;
    int[] pre = new int[n+1];
    for (int i = 0; i < n; i++) pre[i+1] = pre[i] + stones[i];
    int[][] dp = new int[n][n];
    for (int len = K; len <= n; len++) {
        for (int i = 0; i + len - 1 < n; i++) {
            int j = i + len - 1;
            dp[i][j] = Integer.MAX_VALUE;
            for (int m = i; m < j; m += K-1) {
                dp[i][j] = Math.min(dp[i][j], dp[i][m] + dp[m+1][j]);
            }
            if ((len - 1) % (K - 1) == 0) {
                dp[i][j] += pre[j+1] - pre[i];
            }
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^3 / (K-1))`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[split m step K-1]
  B --> C[add merge cost if allowed]
```
