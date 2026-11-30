---
notion_page_id: 3f5db6aa-17a8-812e-90bd-f2af00605256
---
# 051. Binary search

## Summary
Find an element in a sorted array using binary search.

## Pattern
Binary search.

## Approach
Keep left/right bounds and compare mid with target.

## Step-by-Step
1. Set left = 0, right = n - 1.
2. Compute mid.
3. If nums[mid] == target return mid.
4. If nums[mid] < target, move left; else move right.

## Example
Input: nums = [1,3,5,7,9], target = 7
Output: 3

## Code Skeleton (Java)
```java
int binarySearch(int[] nums, int target) {
    int l = 0, r = nums.length - 1;
    while (l <= r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] == target) return mid;
        else if (nums[mid] < target) l = mid + 1;
        else r = mid - 1;
    }
    return -1;
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[mid]
  B --> C{nums[mid] == target?}
  C -->|Yes| D[Return mid]
  C -->|No| E{nums[mid] < target?}
  E -->|Yes| F[l=mid+1]
  E -->|No| G[r=mid-1]
  F --> B
  G --> B
```
