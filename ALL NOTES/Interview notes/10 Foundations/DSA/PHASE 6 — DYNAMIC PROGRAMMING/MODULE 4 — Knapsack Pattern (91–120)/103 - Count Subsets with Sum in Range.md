---
notion_page_id: 3f5db6aa-17a8-81c7-b58c-c62dc8bc3dca
---
# 103 - Count Subsets with Sum in Range

## Summary
Count number of subsets with sum in `[L, R]`.

## DP State
`dp[s]` = number of subsets with sum `s`.

## Steps
1. Compute `dp` for all sums.
2. Sum `dp[L..R]`.

## Java Skeleton
```java
long countSubsetsInRange(int[] nums, int L, int R) {
    int sum = 0; for (int x : nums) sum += x;
    long[] dp = new long[sum+1];
    dp[0] = 1;
    for (int num : nums) {
        for (int s = sum; s >= num; s--) {
            dp[s] += dp[s - num];
        }
    }
    long ans = 0;
    for (int s = L; s <= R && s <= sum; s++) ans += dp[s];
    return ans;
}
```

## Complexity
Time: `O(n*sum)`
Space: `O(sum)`

## Diagram
```mermaid
flowchart TD
  A[subset sums] --> B[sum dp[L..R]]
```
