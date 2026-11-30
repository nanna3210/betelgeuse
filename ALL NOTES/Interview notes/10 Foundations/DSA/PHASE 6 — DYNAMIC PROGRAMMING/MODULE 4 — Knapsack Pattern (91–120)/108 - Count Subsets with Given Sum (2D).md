---
notion_page_id: 3f5db6aa-17a8-81e6-8be3-de18cb142876
---
# 108 - Count Subsets with Sum Using 2D DP

## Summary
Count subsets with sum `S` using a 2D DP table (useful for explanation or reconstruction).

## DP State
`dp[i][s]` = number of ways to form sum `s` using first `i` items.

## Transition
`dp[i][s] = dp[i-1][s] + dp[i-1][s - nums[i-1]]` if `nums[i-1] <= s`.

## Java Skeleton
```java
int countSubsets2D(int[] nums, int S) {
    int n = nums.length;
    int[][] dp = new int[n+1][S+1];
    for (int i = 0; i <= n; i++) dp[i][0] = 1;
    for (int i = 1; i <= n; i++) {
        for (int s = 0; s <= S; s++) {
            dp[i][s] = dp[i-1][s];
            if (nums[i-1] <= s) dp[i][s] += dp[i-1][s - nums[i-1]];
        }
    }
    return dp[n][S];
}
```

## Complexity
Time: `O(n*S)`
Space: `O(n*S)`

## Diagram
```mermaid
flowchart TD
  A[dp[i-1][s]] --> C[dp[i][s]]
  B[dp[i-1][s-num]] --> C
```
