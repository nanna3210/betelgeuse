---
notion_page_id: 3f5db6aa-17a8-81d0-908b-fc80de21efb9
---
# 053. Search insert position

## Summary
Find the index where target should be inserted in sorted order.

## Pattern
Binary search (lower bound).

## Approach
Find the first index where nums[i] >= target.

## Step-by-Step
1. Set left = 0, right = n.
2. While left < right, compute mid.
3. If nums[mid] < target, move left; else move right.
4. Return left.

## Example
Input: nums = [1,3,5,6], target = 5
Output: 2

## Code Skeleton (Java)
```java
int searchInsert(int[] nums, int target) {
    int l = 0, r = nums.length;
    while (l < r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] < target) l = mid + 1;
        else r = mid;
    }
    return l;
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n] --> B[mid]
  B --> C{nums[mid] < target?}
  C -->|Yes| D[l=mid+1]
  C -->|No| E[r=mid]
  D --> B
  E --> B
```
