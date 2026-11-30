---
notion_page_id: 3f5db6aa-17a8-8104-b88e-df8811799142
---
# 101 - Minimum Number of Coins (Unbounded)

## Summary
Find the minimum number of coins needed to make a target amount (unlimited coins).

## DP State
`dp[x]` = minimum coins to make sum `x`.

## Transition
`dp[x] = min(dp[x], 1 + dp[x - coin])` for all coins.

## Base
`dp[0] = 0`, initialize others to INF.

## Java Skeleton
```java
int coinChangeMin(int[] coins, int amount) {
    int INF = amount + 1;
    int[] dp = new int[amount+1];
    java.util.Arrays.fill(dp, INF);
    dp[0] = 0;
    for (int c : coins) {
        for (int x = c; x <= amount; x++) {
            dp[x] = Math.min(dp[x], 1 + dp[x - c]);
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
  A[dp[x]] --> B[min of 1 + dp[x-coin]]
```
