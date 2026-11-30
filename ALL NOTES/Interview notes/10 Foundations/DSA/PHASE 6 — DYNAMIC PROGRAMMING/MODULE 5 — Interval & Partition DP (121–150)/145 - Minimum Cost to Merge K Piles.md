---
notion_page_id: 3f5db6aa-17a8-8189-954c-f980e678ef00
---
# 145 - Minimum Cost to Merge K Piles

## Summary
General interval DP variant of merge stones: merge exactly K piles each time to minimize cost.

## DP State
`dp[i][j]` = min cost to merge piles `i..j` into as few piles as possible.

## Transition
Split by `m` step `K-1`, add sum if mergeable.

## Java Skeleton
```java
int mergeK(int[] stones, int K) {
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
            if ((len - 1) % (K - 1) == 0) dp[i][j] += pre[j+1] - pre[i];
        }
    }
    return dp[0][n-1];
}
```

## Complexity
Time: `O(n^3)`
Space: `O(n^2)`

## Diagram
```mermaid
flowchart TD
  A[i..j] --> B[split step K-1]
  B --> C[add sum if mergeable]
```
