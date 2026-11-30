---
notion_page_id: 3f5db6aa-17a8-81c7-8119-d1d2b585e331
---
# 115 - Count Subsets with Sum Using Exactly K Items

## Summary
Count number of subsets with sum `S` using exactly `K` items.

## DP State
`dp[k][s]` = number of ways to make sum `s` using exactly `k` items.

## Transition
For each num:
`dp[k][s] += dp[k-1][s - num]` (iterate backward in k and s).

## Java Skeleton
```java
int countSubsetsExactK(int[] nums, int S, int K) {
    int[][] dp = new int[K+1][S+1];
    dp[0][0] = 1;
    for (int num : nums) {
        for (int k = K; k >= 1; k--) {
            for (int s = S; s >= num; s--) {
                dp[k][s] += dp[k-1][s - num];
            }
        }
    }
    return dp[K][S];
}
```

## Complexity
Time: `O(n*K*S)`
Space: `O(K*S)`

## Diagram
```mermaid
flowchart TD
  A[dp[k-1][s-num]] --> B[dp[k][s]]
```
