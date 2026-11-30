---
notion_page_id: 3f5db6aa-17a8-8187-a505-fab2924fe922
---
# 093 - Target Sum

## Summary
Assign `+` or `-` to each number to reach target sum.

## Key Idea
Convert to subset sum:
Let `P` be sum of positive numbers. Then:
`P - (total - P) = target` → `P = (target + total) / 2`.
So count subsets with sum `P`.

## DP State
`dp[w]` = number of ways to reach sum `w`.

## Java Skeleton
```java
int findTargetSumWays(int[] nums, int target) {
    int total = 0; for (int x : nums) total += x;
    if (total < Math.abs(target) || (total + target) % 2 != 0) return 0;
    int P = (total + target) / 2;
    int[] dp = new int[P+1];
    dp[0] = 1;
    for (int num : nums) {
        for (int w = P; w >= num; w--) {
            dp[w] += dp[w - num];
        }
    }
    return dp[P];
}
```

## Complexity
Time: `O(n*P)`
Space: `O(P)`

## Diagram
```mermaid
flowchart TD
  A[transform to subset sum] --> B[count subsets]
```
