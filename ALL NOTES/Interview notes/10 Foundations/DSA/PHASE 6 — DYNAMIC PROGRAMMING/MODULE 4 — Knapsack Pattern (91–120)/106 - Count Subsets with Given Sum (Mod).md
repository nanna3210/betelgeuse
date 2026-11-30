---
notion_page_id: 3f5db6aa-17a8-8186-988f-e98fadb9e37e
---
# 106 - Count Subsets with Given Sum (Large Counts Mod)

## Summary
Count number of subsets with sum `S`, return modulo `1e9+7`.

## DP State
`dp[s]` = number of ways to make sum `s`.

## Java Skeleton
```java
int countSubsetsMod(int[] nums, int S) {
    int MOD = 1_000_000_007;
    int[] dp = new int[S+1];
    dp[0] = 1;
    for (int num : nums) {
        for (int s = S; s >= num; s--) {
            dp[s] = (dp[s] + dp[s - num]) % MOD;
        }
    }
    return dp[S];
}
```

## Complexity
Time: `O(n*S)`
Space: `O(S)`

## Diagram
```mermaid
flowchart TD
  A[dp[s]] --> B[(dp[s]+dp[s-num]) mod M]
```
