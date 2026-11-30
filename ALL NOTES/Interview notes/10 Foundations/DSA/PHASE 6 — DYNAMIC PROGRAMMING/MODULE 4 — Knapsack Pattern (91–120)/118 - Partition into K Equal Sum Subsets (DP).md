---
notion_page_id: 3f5db6aa-17a8-81c1-bf21-d8b64d496558
---
# 118 - Partition Array into K Equal Sum Subsets (DP)

## Summary
Check if array can be partitioned into `K` subsets each with equal sum.

## Key Idea
Use bitmask DP: `dp[mask]` = current sum modulo target.

## DP State
`dp[mask] = currentSumModTarget` or `-1` if impossible.

## Steps
1. Compute target = total/K. If total % K != 0 → false.
2. Use bitmask DP to fill subsets.

## Java Skeleton
```java
boolean canPartitionKSubsets(int[] nums, int K) {
    int sum = 0; for (int x : nums) sum += x;
    if (sum % K != 0) return false;
    int target = sum / K;
    int n = nums.length;
    int size = 1 << n;
    int[] dp = new int[size];
    java.util.Arrays.fill(dp, -1);
    dp[0] = 0;

    for (int mask = 0; mask < size; mask++) {
        if (dp[mask] == -1) continue;
        for (int i = 0; i < n; i++) {
            if ((mask & (1 << i)) == 0) {
                int next = dp[mask] + nums[i];
                if (next <= target) {
                    dp[mask | (1 << i)] = next % target;
                }
            }
        }
    }
    return dp[size - 1] == 0;
}
```

## Complexity
Time: `O(n * 2^n)`
Space: `O(2^n)`

## Diagram
```mermaid
flowchart TD
  A[mask] --> B[add unused item]
  B --> C[sum mod target]
```
