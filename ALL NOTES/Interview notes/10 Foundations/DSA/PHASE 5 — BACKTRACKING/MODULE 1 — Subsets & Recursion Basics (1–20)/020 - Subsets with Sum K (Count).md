---
notion_page_id: 3f5db6aa-17a8-819c-9046-fd0c3926c10c
---
# 020 - Subsets with Sum K (Count)

## Summary
Count number of subsets that sum to K.

## Pattern
Backtracking count (can be converted to DP).

## Approach
Include/exclude each element and count solutions.

## Step-by-Step
1. If idx==n, return 1 if sum==K else 0.
2. Recurse with include and exclude.

## Example
Input: nums=[1,2,3], K=3
Output: 2 ([1,2], [3])

## Code Skeleton (Java)
```java
int countSubsets(int[] nums, int idx, int sum, int K) {
    if (idx == nums.length) return sum == K ? 1 : 0;
    return countSubsets(nums, idx + 1, sum + nums[idx], K) +
           countSubsets(nums, idx + 1, sum, K);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[idx] --> B[Take]
  A --> C[Skip]
```
