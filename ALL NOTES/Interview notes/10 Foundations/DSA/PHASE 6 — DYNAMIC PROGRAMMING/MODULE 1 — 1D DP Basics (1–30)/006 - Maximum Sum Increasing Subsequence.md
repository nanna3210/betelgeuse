---
notion_page_id: 3f5db6aa-17a8-8127-8cd9-d73ef185d8c4
---
# 006 - Maximum Sum Increasing Subsequence

## Summary
Find maximum sum of an increasing subsequence.

## Pattern
1D DP (LIS variant).

## Approach
dp[i] = nums[i] + max(dp[j]) for j<i and nums[j]<nums[i].

## Step-by-Step
1. Initialize dp[i]=nums[i].
2. For i from 0..n-1, for j<i:
3. If nums[j]<nums[i], dp[i]=max(dp[i], dp[j]+nums[i]).
4. Answer is max dp[i].

## Example
Input: [1,101,2,3,100,4,5]
Output: 106 (1+2+3+100)

## Code Skeleton (Java)
```java
int maxSumIS(int[] nums) {
    int n = nums.length;
    int[] dp = new int[n];
    int best = 0;
    for (int i = 0; i < n; i++) {
        dp[i] = nums[i];
        for (int j = 0; j < i; j++) {
            if (nums[j] < nums[i]) dp[i] = Math.max(dp[i], dp[j] + nums[i]);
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
  A[dp[i]=nums[i]] --> B[Check j<i]
  B --> C[Update dp[i]]
```
