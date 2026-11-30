---
notion_page_id: 3f5db6aa-17a8-8133-a3f3-ec0a10976b36
---
# 014 - Longest Increasing Subsequence

## Summary
Find the length of LIS.

## Pattern
DP (O(n^2)).

## Approach
dp[i] = 1 + max(dp[j]) for j<i and nums[j]<nums[i].

## Step-by-Step
1. Initialize dp[i]=1.
2. For each i, check all j<i.
3. Update dp[i].
4. Return max dp.

## Example
Input: [10,9,2,5,3,7,101,18]
Output: 4

## Code Skeleton (Java)
```java
int lengthOfLIS(int[] nums) {
    int n = nums.length;
    int[] dp = new int[n];
    Arrays.fill(dp, 1);
    int best = 1;
    for (int i = 0; i < n; i++) {
        for (int j = 0; j < i; j++) {
            if (nums[j] < nums[i]) dp[i] = Math.max(dp[i], dp[j] + 1);
        }
        best = Math.max(best, dp[i]);
    }
    return best;
}
```

## Complexity
- Time: O(n^2)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[i] --> B[Check j<i]
  B --> C[Update dp[i]]
```
