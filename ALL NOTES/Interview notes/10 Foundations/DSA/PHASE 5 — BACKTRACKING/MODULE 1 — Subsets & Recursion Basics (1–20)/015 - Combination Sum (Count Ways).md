---
notion_page_id: 3f5db6aa-17a8-81e8-9d8c-fb0ac5d17716
---
# 015 - Combination Sum (Count Ways)

## Summary
Count the number of combinations that sum to target.

## Pattern
Backtracking counting.

## Approach
Recurse with include/exclude and count ways.

## Step-by-Step
1. If target == 0, return 1.
2. If target < 0 or idx == n, return 0.
3. Choose nums[idx] or skip.

## Example
Input: nums=[1,2,3], target=4
Output: 7 (order matters if allowed)

## Code Skeleton (Java)
```java
int countWays(int[] nums, int idx, int target) {
    if (target == 0) return 1;
    if (target < 0 || idx == nums.length) return 0;
    return countWays(nums, idx, target - nums[idx]) + countWays(nums, idx + 1, target);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[Take]
  A --> C[Skip]
```
