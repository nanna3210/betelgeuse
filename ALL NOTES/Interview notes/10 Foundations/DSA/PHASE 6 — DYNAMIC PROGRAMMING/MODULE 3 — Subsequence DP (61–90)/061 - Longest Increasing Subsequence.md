---
notion_page_id: 3f5db6aa-17a8-8123-99f6-efdc51921ceb
---
# 061 - Longest Increasing Subsequence

## Summary
Given an array, find the length of the longest strictly increasing subsequence (not necessarily contiguous).

## Why This Matters
LIS is a core pattern for subsequence DP. Many harder problems reduce to it.

## DP State (O(n^2) classic)
`dp[i]` = length of LIS ending at index `i`.

## Transition
For each `j < i`:
If `arr[j] < arr[i]`, then `dp[i] = max(dp[i], dp[j] + 1)`.

## Base
Every single element is a subsequence of length 1.

## Steps
1. Initialize all `dp[i] = 1`.
2. For each `i`, scan all `j < i`.
3. Update `dp[i]` if `arr[j] < arr[i]`.
4. Answer is `max(dp)`.

## Example
Array: `[10, 9, 2, 5, 3, 7, 101, 18]`
LIS length = 4 (2, 3, 7, 101).

## Dry Run (partial)
- `i=2 (2)` → `dp[2]=1`
- `i=3 (5)` → can extend `2`, so `dp[3]=2`
- `i=5 (7)` → extend `2 or 5`, `dp[5]=3`
- `i=6 (101)` → extend best `3`, so `dp[6]=4`

## Java Skeleton (O(n^2))
```java
int lengthOfLIS(int[] nums) {
    int n = nums.length;
    int[] dp = new int[n];
    java.util.Arrays.fill(dp, 1);
    int best = 1;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (nums[j] < nums[i]) {
                dp[i] = Math.max(dp[i], dp[j] + 1);
            }
        }
        best = Math.max(best, dp[i]);
    }
    return best;
}
```

## Extra (O(n log n) idea)
Maintain `tails[k]` = smallest possible tail of an increasing subsequence of length `k+1`.
Use binary search to update. (Length only, not sequence.)

## Complexity
Time: `O(n^2)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[i] --> B[check all j < i]
  B --> C[if nums[j] < nums[i], dp[i] = max(dp[i], dp[j] + 1)]
```
