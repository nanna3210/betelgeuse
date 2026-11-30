---
notion_page_id: 3f5db6aa-17a8-81ee-ad4e-ee4bd1cf5918
---
# 023 - Next Permutation

## Summary
Rearrange numbers into the next lexicographic permutation.

## Pattern
Greedy + reverse suffix.

## Approach
Find pivot (first decreasing from right), swap with next larger, reverse suffix.

## Step-by-Step
1. Find i where nums[i] < nums[i+1] from right.
2. Find j from right where nums[j] > nums[i].
3. Swap i and j.
4. Reverse nums[i+1..end].

## Example
Input: [1,2,3]
Output: [1,3,2]

## Code Skeleton (Java)
```java
void nextPermutation(int[] nums) {
    int i = nums.length - 2;
    while (i >= 0 && nums[i] >= nums[i+1]) i--;
    if (i >= 0) {
        int j = nums.length - 1;
        while (nums[j] <= nums[i]) j--;
        int tmp = nums[i]; nums[i] = nums[j]; nums[j] = tmp;
    }
    reverse(nums, i + 1, nums.length - 1);
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Find pivot] --> B[Swap]
  B --> C[Reverse suffix]
```
