---
notion_page_id: 3f5db6aa-17a8-81b2-8035-d3d360bdae26
---
# 054. Find peak element

## Summary
Find a peak element (greater than neighbors).

## Pattern
Binary search on slope.

## Approach
Compare mid with mid+1 to decide which side contains a peak.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Compute mid.
3. If nums[mid] < nums[mid+1], move left to mid+1 else right to mid.
4. Continue until left == right.

## Example
Input: [1,2,1,3,5,6,4]
Output: 5 (index of value 6)

## Code Skeleton (Java)
```java
int findPeakElement(int[] nums) {
    int l = 0, r = nums.length - 1;
    while (l < r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] < nums[mid + 1]) l = mid + 1;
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
  A[l=0,r=n-1] --> B[mid]
  B --> C{nums[mid] < nums[mid+1]?}
  C -->|Yes| D[l=mid+1]
  C -->|No| E[r=mid]
  D --> B
  E --> B
```
