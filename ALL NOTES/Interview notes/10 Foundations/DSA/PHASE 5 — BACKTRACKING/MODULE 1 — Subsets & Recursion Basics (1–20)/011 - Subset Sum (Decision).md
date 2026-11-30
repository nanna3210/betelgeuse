---
notion_page_id: 3f5db6aa-17a8-8142-9783-c81f9cf8c45e
---
# 011 - Subset Sum (Decision)

## Summary
Check if there exists a subset with sum equal to target.

## Pattern
Backtracking (include/exclude) with pruning.

## Approach
Try including or excluding each number; stop when sum == target or index ends.

## Step-by-Step
1. If target == 0, return true.
2. If index == n, return false.
3. Choose current number or skip.

## Example
Input: nums=[3,34,4,12,5,2], target=9
Output: true (4+5)

## Code Skeleton (Java)
```java
boolean subsetSum(int[] nums, int idx, int target) {
    if (target == 0) return true;
    if (idx == nums.length) return false;
    if (nums[idx] <= target && subsetSum(nums, idx + 1, target - nums[idx])) return true;
    return subsetSum(nums, idx + 1, target);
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
