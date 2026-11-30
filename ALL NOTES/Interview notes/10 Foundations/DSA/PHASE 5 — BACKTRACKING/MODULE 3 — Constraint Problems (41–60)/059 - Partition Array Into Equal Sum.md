---
notion_page_id: 3f5db6aa-17a8-81ea-9df6-e9e1e1c0e746
---
# 059 - Partition Array Into Equal Sum

## Summary
Decide if array can be partitioned into two equal-sum subsets.

## Pattern
Backtracking subset sum.

## Approach
Target is total/2; check if subset sum exists.

## Step-by-Step
1. Sum all; if odd, return false.
2. Backtrack to find subset sum = total/2.

## Example
Input: [1,5,11,5]
Output: true

## Code Skeleton (Java)
```java
boolean canPartition(int[] nums) {
    int sum = 0; for (int x : nums) sum += x;
    if (sum % 2 != 0) return false;
    return subsetSum(nums, 0, sum / 2);
}
```

## Complexity
- Time: O(2^n)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[choose]
```
