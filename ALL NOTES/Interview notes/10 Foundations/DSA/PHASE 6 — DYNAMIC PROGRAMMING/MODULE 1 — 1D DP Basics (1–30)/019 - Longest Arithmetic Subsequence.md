---
notion_page_id: 3f5db6aa-17a8-8114-a171-fae9fd6b294e
---
# 019 - Longest Arithmetic Subsequence

## Summary
Find length of longest arithmetic subsequence.

## Pattern
DP with hash maps.

## Approach
dp[i][diff] = length of arithmetic subseq ending at i with diff.

## Step-by-Step
1. For each pair (j,i), diff = nums[i]-nums[j].
2. dp[i][diff] = dp[j][diff] + 1.
3. Track best.

## Example
Input: [3,6,9,12]
Output: 4

## Code Skeleton (Java)
```java
int longestArithSeqLength(int[] nums) {
    int n = nums.length, best = 0;
    Map<Integer, Integer>[] dp = new HashMap[n];
    for (int i = 0; i < n; i++) {
        dp[i] = new HashMap<>();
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
- Time: O(n^2)
- Space: O(n^2)

## Diagram
```mermaid
flowchart LR
  A[pair (j,i)] --> B[diff]
  B --> C[dp update]
```
