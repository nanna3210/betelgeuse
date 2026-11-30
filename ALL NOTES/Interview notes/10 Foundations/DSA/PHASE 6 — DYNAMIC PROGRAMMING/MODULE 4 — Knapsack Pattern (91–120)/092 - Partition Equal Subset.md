---
notion_page_id: 3f5db6aa-17a8-818c-8855-d806d6209626
---
# 092 - Partition Equal Subset

## Summary
Check if array can be partitioned into two subsets with equal sum.

## Key Idea
Target sum = total/2. This is subset sum.

## DP State
`dp[w]` = true if some subset sums to `w`.

## Transition
For each num, update `dp[w] |= dp[w-num]` in reverse.

## Java Skeleton
```java
boolean canPartition(int[] nums) {
    int sum = 0; for (int x : nums) sum += x;
    if (sum % 2 != 0) return false;
    int target = sum / 2;
    boolean[] dp = new boolean[target+1];
    dp[0] = true;
    for (int num : nums) {
        for (int w = target; w >= num; w--) {
            dp[w] = dp[w] || dp[w - num];
        }
    }
    return dp[target];
}
```

## Complexity
Time: `O(n*target)`
Space: `O(target)`

## Diagram
```mermaid
flowchart TD
  A[num] --> B[update dp backwards]
```
