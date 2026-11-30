---
notion_page_id: 3f5db6aa-17a8-81b8-9f89-f8094bf4d5a7
---
# 056. Find minimum in rotated sorted array

## Summary
Find the minimum element in a rotated sorted array.

## Pattern
Binary search on pivot.

## Approach
Compare mid with right to decide which side contains min.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Compute mid.
3. If nums[mid] > nums[right], min is in right half; else in left.
4. Continue until left == right.

## Example
Input: [3,4,5,1,2]
Output: 1

## Code Skeleton (Java)
```java
int findMin(int[] nums) {
    int l = 0, r = nums.length - 1;
    while (l < r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] > nums[r]) l = mid + 1;
        else r = mid;
    }
    return nums[l];
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[mid]
  B --> C{nums[mid] > nums[r]?}
  C -->|Yes| D[l=mid+1]
  C -->|No| E[r=mid]
  D --> B
  E --> B
```
