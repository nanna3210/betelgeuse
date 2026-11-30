---
notion_page_id: 3f5db6aa-17a8-8112-acf2-d11d6bd74113
---
# 107 - Minimum Subset Sum Difference (DP Table)

## Summary
Alternative full DP-table version for minimum difference (useful to recover subset).

## DP State
`dp[i][s]` = true if subset sum `s` achievable with first `i` items.

## Steps
1. Fill dp.
2. Check last row for sums near `total/2`.

## Java Skeleton
```java
int minDiffTable(int[] nums) {
    int n = nums.length;
    int sum = 0; for (int x : nums) sum += x;
    boolean[][] dp = new boolean[n+1][sum+1];
    for (int i = 0; i <= n; i++) dp[i][0] = true;
    for (int i = 1; i <= n; i++) {
        for (int s = 1; s <= sum; s++) {
            dp[i][s] = dp[i-1][s];
            if (nums[i-1] <= s) dp[i][s] |= dp[i-1][s - nums[i-1]];
        }
    }
    int best = sum;
    for (int s = 0; s <= sum/2; s++) {
        if (dp[n][s]) best = Math.min(best, sum - 2*s);
    }
    return best;
}
```

## Complexity
Time: `O(n*sum)`
Space: `O(n*sum)`

## Diagram
```mermaid
flowchart TD
  A[dp table] --> B[scan sums near half]
```
