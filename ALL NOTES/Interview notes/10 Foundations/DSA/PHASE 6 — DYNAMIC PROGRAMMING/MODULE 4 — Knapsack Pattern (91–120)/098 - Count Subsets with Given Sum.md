---
notion_page_id: 3f5db6aa-17a8-8138-afcc-f4f01f16fdd2
---
# 098 - Count Subsets with Given Sum

## Summary
Count number of subsets with sum exactly `S`.

## DP State
`dp[w]` = number of ways to make sum `w`.

## Transition
For each num:
`dp[w] += dp[w - num]` (iterate backward).

## Java Skeleton
```java
int countSubsets(int[] nums, int S) {
    int[] dp = new int[S+1];
    dp[0] = 1;
    for (int num : nums) {
        for (int w = S; w >= num; w--) {
            dp[w] += dp[w - num];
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
  A[num] --> B[dp[w] += dp[w-num]]
```
