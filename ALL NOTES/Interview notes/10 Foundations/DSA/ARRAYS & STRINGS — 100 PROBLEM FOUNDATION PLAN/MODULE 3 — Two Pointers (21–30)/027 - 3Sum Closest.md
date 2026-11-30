---
notion_page_id: 3f5db6aa-17a8-81a7-ae61-f2da4c81002b
---
# 027. 3Sum Closest

## Summary
Find three numbers whose sum is closest to target.

## Pattern
Sort + two pointers.

## Approach
Fix one number, then use two pointers for closest sum.

## Step-by-Step
1. Sort array.
2. For each i, use left/right to check sums.
3. Update best difference.
4. Move pointers based on sum vs target.

## Example
Input: nums = [-1,2,1,-4], target = 1
Output: 2

## Code Skeleton (Java)
```java
int threeSumClosest(int[] nums, int target) {
    Arrays.sort(nums);
    int best = nums[0] + nums[1] + nums[2];
    for (int i = 0; i < nums.length - 2; i++) {
        int l = i + 1, r = nums.length - 1;
        while (l < r) {
            int sum = nums[i] + nums[l] + nums[r];
            if (Math.abs(sum - target) < Math.abs(best - target)) best = sum;
            if (sum < target) l++;
            else if (sum > target) r--;
            else return target;
        }
    }
    return best;
}
```

## Complexity
- Time: O(n^2)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Sort array] --> B[Fix i]
  B --> C[Two pointers]
  C --> D{sum closer?}
  D -->|Yes| E[Update best]
  D -->|No| F[Move pointers]
  E --> C
  F --> C
```
