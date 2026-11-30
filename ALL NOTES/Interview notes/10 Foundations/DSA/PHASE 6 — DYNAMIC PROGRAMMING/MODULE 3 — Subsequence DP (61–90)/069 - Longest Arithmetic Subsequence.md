---
notion_page_id: 3f5db6aa-17a8-8137-ab82-e9adcc612beb
---
# 069 - Longest Arithmetic Subsequence

## Summary
Find the length of the longest subsequence where the difference between consecutive elements is constant.

## DP State
`dp[i][diff]` = length of LAS ending at index `i` with common difference `diff`.

## Transition
For each pair `j < i`:
`diff = nums[i] - nums[j]`
`dp[i][diff] = dp[j][diff] + 1` (or 2 if new).

## Steps
1. For each `i`, keep a hash map of diffs.
2. Update using previous maps.
3. Track global max.

## Java Skeleton
```java
int longestArithSeqLength(int[] nums) {
    int n = nums.length;
    java.util.Map<Integer, Integer>[] dp = new java.util.HashMap[n];
    for (int i = 0; i < n; i++) dp[i] = new java.util.HashMap<>();
    int best = 2;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            int diff = nums[i] - nums[j];
            int len = dp[j].getOrDefault(diff, 1) + 1;
            dp[i].put(diff, Math.max(dp[i].getOrDefault(diff, 0), len));
            best = Math.max(best, dp[i].get(diff));
        }
    }
    return best;
}
```

## Complexity
Time: `O(n^2)`
Space: `O(n^2)` worst-case.

## Diagram
```mermaid
flowchart TD
  A[i] --> B[for all j < i]
  B --> C[diff = nums[i]-nums[j]]
  C --> D[dp[i][diff] = dp[j][diff] + 1]
```
