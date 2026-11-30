---
notion_page_id: 3f5db6aa-17a8-814b-a34a-f5cb16aad540
---
# 057. Find first and last position

## Summary
Find the starting and ending index of a target in a sorted array.

## Pattern
Binary search for boundaries.

## Approach
Run two binary searches: leftmost and rightmost.

## Step-by-Step
1. Binary search for first occurrence.
2. Binary search for last occurrence.
3. Return both indices.

## Example
Input: nums = [5,7,7,8,8,10], target = 8
Output: [3,4]

## Code Skeleton (Java)
```java
int[] searchRange(int[] nums, int target) {
    return new int[]{first(nums, target), last(nums, target)};
}

int first(int[] nums, int target) {
    int l = 0, r = nums.length - 1, ans = -1;
    while (l <= r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] >= target) {
            if (nums[mid] == target) ans = mid;
            r = mid - 1;
        } else l = mid + 1;
    }
    return ans;
}

int last(int[] nums, int target) {
    int l = 0, r = nums.length - 1, ans = -1;
    while (l <= r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] <= target) {
            if (nums[mid] == target) ans = mid;
            l = mid + 1;
        } else r = mid - 1;
    }
    return ans;
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Binary search left boundary] --> B[Binary search right boundary]
  B --> C[Return indices]
```
