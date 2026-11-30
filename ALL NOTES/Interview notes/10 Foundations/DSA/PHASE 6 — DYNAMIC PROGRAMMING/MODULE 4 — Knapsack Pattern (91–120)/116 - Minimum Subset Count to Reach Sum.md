---
notion_page_id: 3f5db6aa-17a8-816a-9114-f97d6e214416
---
# 116 - Minimum Subset Count to Reach Sum

## Summary
Find the minimum number of items needed to reach sum `S` (0/1 items).

## DP State
`dp[s]` = min items to reach sum `s`.

## Transition
`dp[s] = min(dp[s], 1 + dp[s - num])` (iterate backward).

## Java Skeleton
```java
int minItemsToSum(int[] nums, int S) {
    int INF = 1_000_000_000;
    int[] dp = new int[S+1];
    java.util.Arrays.fill(dp, INF);
    dp[0] = 0;
    for (int num : nums) {
        for (int s = S; s >= num; s--) {
            dp[s] = Math.min(dp[s], 1 + dp[s - num]);
        }
    }
    return dp[S] == INF ? -1 : dp[S];
}
```

## Complexity
Time: `O(n*S)`
Space: `O(S)`

## Diagram
```mermaid
flowchart TD
  A[0/1 update] --> B[min items]
```
