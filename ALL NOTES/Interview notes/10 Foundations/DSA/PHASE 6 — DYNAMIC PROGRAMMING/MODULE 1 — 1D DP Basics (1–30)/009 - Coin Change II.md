---
notion_page_id: 3f5db6aa-17a8-8102-ad4d-d17c1550846c
---
# 009 - Coin Change II

## Summary
Count number of ways to make amount using coins (order doesn't matter).

## Pattern
1D DP (counting combinations).

## Approach
dp[x] = number of ways to make x. For each coin, update dp from coin..amount.

## Step-by-Step
1. dp[0]=1.
2. For each coin:
3. For x from coin..amount: dp[x]+=dp[x-coin].

## Example
Input: coins=[1,2,5], amount=5
Output: 4

## Code Skeleton (Java)
```java
int change(int amount, int[] coins) {
    int[] dp = new int[amount + 1];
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
- Time: O(amount * coins)
- Space: O(amount)

## Diagram
```mermaid
flowchart LR
  A[dp[x]] --> B[dp[x-coin]]
  B --> C[add]
```
