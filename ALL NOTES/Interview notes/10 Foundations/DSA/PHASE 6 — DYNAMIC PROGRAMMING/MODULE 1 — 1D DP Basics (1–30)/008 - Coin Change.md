---
notion_page_id: 3f5db6aa-17a8-812e-8274-e687956af8b8
---
# 008 - Coin Change

## Summary
Find minimum number of coins to make a given amount.

## Pattern
1D DP (minimization).

## Approach
dp[x] = min coins to make x. Initialize dp[0]=0 and update.

## Step-by-Step
1. Fill dp with amount+1.
2. dp[0]=0.
3. For each coin, for x from coin..amount:
4. dp[x] = min(dp[x], dp[x-coin]+1).

## Example
Input: coins=[1,2,5], amount=11
Output: 3 (5+5+1)

## Code Skeleton (Java)
```java
int coinChange(int[] coins, int amount) {
    int[] dp = new int[amount + 1];
    Arrays.fill(dp, amount + 1);
    dp[0] = 0;
    for (int coin : coins) {
        for (int x = coin; x <= amount; x++) {
            dp[x] = Math.min(dp[x], dp[x - coin] + 1);
        }
    }
    return dp[amount] > amount ? -1 : dp[amount];
}
```

## Complexity
- Time: O(amount * coins)
- Space: O(amount)

## Diagram
```mermaid
flowchart LR
  A[dp[x]] --> B[dp[x-coin]+1]
  B --> C[min]
```
