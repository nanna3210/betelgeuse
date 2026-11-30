---
notion_page_id: 3f5db6aa-17a8-81a7-8c5c-ccc5e20763d1
---
# 105 - Subset Sum (Decision)

## Summary
Determine if there exists a subset with sum exactly `S`.

## DP State
`dp[s]` = true if sum `s` achievable.

## Transition
`dp[s] |= dp[s - num]` (iterate backward).

## Java Skeleton
```java
boolean subsetSum(int[] nums, int S) {
    boolean[] dp = new boolean[S+1];
    dp[0] = true;
    for (int num : nums) {
        for (int s = S; s >= num; s--) {
            dp[s] = dp[s] || dp[s - num];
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
  A[dp[s]] --> B[dp[s] OR dp[s-num]]
```
