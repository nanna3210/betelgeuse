---
notion_page_id: 3f5db6aa-17a8-818a-885e-cd6d5eccf2ac
---
# 100 - Coin Change Variation

## Summary
Count number of ways to make amount using coins (order doesn't matter).

## DP State
`dp[x]` = number of ways to make sum `x`.

## Transition
For each coin:
`dp[x] += dp[x - coin]` (iterate forward).

## Java Skeleton
```java
int change(int amount, int[] coins) {
    int[] dp = new int[amount+1];
    dp[0] = 1;
    for (int coin : coins) {
        for (int x = coin; x <= amount; x++) {
            dp[x] += dp[x - coin];
        }
    }
    return dp[amount];
}
```

## Complexity
Time: `O(n*amount)`
Space: `O(amount)`

## Diagram
```mermaid
flowchart TD
  A[coin] --> B[dp[x] += dp[x-coin]]
```
