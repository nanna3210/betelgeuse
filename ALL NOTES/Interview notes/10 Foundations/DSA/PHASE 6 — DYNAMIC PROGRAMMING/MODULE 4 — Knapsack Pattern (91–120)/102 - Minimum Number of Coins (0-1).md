---
notion_page_id: 3f5db6aa-17a8-818a-bf81-c85d160151f6
---
# 102 - Minimum Number of Coins (Exact K Types)

## Summary
Use each coin type at most once (0/1) to make the target amount with minimum number of coins.

## DP State
`dp[x]` = minimum coins to make sum `x`.

## Transition
For each coin (0/1):
`dp[x] = min(dp[x], 1 + dp[x - coin])` iterating backward.

## Java Skeleton
```java
int minCoins01(int[] coins, int amount) {
    int INF = amount + 1;
    int[] dp = new int[amount+1];
    java.util.Arrays.fill(dp, INF);
    dp[0] = 0;
    for (int coin : coins) {
        for (int x = amount; x >= coin; x--) {
            dp[x] = Math.min(dp[x], 1 + dp[x - coin]);
        }
    }
    return dp[amount] == INF ? -1 : dp[amount];
}
```

## Complexity
Time: `O(n*amount)`
Space: `O(amount)`

## Diagram
```mermaid
flowchart TD
  A[0/1 update backward] --> B[min coins]
```
