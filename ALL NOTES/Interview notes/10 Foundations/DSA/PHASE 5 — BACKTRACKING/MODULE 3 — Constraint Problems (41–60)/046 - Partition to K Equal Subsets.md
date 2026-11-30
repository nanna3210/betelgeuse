---
notion_page_id: 3f5db6aa-17a8-817f-9916-cdd8160375d4
---
# 046 - Partition to K Equal Subsets

## Summary
Determine if array can be partitioned into k subsets with equal sum.

## Pattern
Backtracking with buckets.

## Approach
Try placing each number into a bucket; prune when bucket exceeds target.

## Step-by-Step
1. Compute target sum per bucket.
2. Sort nums descending.
3. Place each num into buckets.

## Example
Input: nums=[4,3,2,3,5,2,1], k=4
Output: true

## Code Skeleton (Java)
```java
boolean canPartitionKSubsets(int[] nums, int k) {
    int sum = 0; for (int x : nums) sum += x;
    if (sum % k != 0) return false;
    Arrays.sort(nums);
    int[] buckets = new int[k];
    return backtrack(nums, nums.length - 1, buckets, sum / k);
}
```

## Complexity
- Time: Exponential
- Space: O(k)

## Diagram
```mermaid
flowchart TD
  A[num] --> B[place in bucket]
```
