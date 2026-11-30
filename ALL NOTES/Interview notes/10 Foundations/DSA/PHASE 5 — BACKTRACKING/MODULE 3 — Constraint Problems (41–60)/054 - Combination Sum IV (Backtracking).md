---
notion_page_id: 3f5db6aa-17a8-81fe-8fab-ef03052835f0
---
# 054 - Combination Sum IV (Backtracking)

## Summary
Count number of sequences that sum to target (order matters).

## Pattern
Backtracking counting.

## Approach
Try each number as next element, recurse with reduced target.

## Step-by-Step
1. If target==0, count 1.
2. For each num: recurse with target-num.

## Example
Input: nums=[1,2,3], target=4
Output: 7

## Code Skeleton (Java)
```java
int combSum4(int[] nums, int target) {
    if (target == 0) return 1;
    int count = 0;
    for (int x : nums) if (x <= target) count += combSum4(nums, target - x);
    return count;
}
```

## Complexity
- Time: Exponential
- Space: O(target)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[choose num]
```
