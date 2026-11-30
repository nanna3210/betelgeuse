---
notion_page_id: 3f5db6aa-17a8-8173-9685-f3d85f94cd69
---
# 023 - Minimum Jumps to Reach End

## Summary
Find minimum jumps to reach end when each value is max jump length.

## Pattern
DP / greedy.

## Approach
dp[i] = min jumps to reach i.

## Step-by-Step
1. dp[0]=0, others=inf.
2. For each i, update reachable j.
3. Return dp[n-1].

## Example
Input: [2,3,1,1,4]
Output: 2

## Code Skeleton (Java)
```java
int minJumps(int[] nums) {
    int n = nums.length;
    int[] dp = new int[n];
    Arrays.fill(dp, n+1);
    dp[0] = 0;
    for (int i = 0; i < n; i++) {
        for (int j = 1; j <= nums[i] && i + j < n; j++) {
            dp[i+j] = Math.min(dp[i+j], dp[i] + 1);
        }
    }
    return dp[n-1];
}
```

## Complexity
- Time: O(n^2)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[i] --> B[update i+j]
```
