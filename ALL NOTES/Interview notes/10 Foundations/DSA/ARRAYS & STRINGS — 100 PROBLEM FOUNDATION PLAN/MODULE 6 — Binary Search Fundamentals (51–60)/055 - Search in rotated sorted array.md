---
notion_page_id: 3f5db6aa-17a8-81f9-b690-c892eb01763d
---
# 055. Search in rotated sorted array

## Summary
Find a target in a rotated sorted array.

## Pattern
Binary search with pivot logic.

## Approach
Determine sorted half and narrow search accordingly.

## Step-by-Step
1. Compute mid.
2. Check if left half is sorted.
3. If target in sorted range, move there; else move to other half.
4. Repeat until found.

## Example
Input: nums = [4,5,6,7,0,1,2], target = 0
Output: 4

## Code Skeleton (Java)
```java
int search(int[] nums, int target) {
    int l = 0, r = nums.length - 1;
    while (l <= r) {
        int mid = l + (r - l) / 2;
        if (nums[mid] == target) return mid;
        if (nums[l] <= nums[mid]) {
            if (nums[l] <= target && target < nums[mid]) r = mid - 1;
            else l = mid + 1;
        } else {
            if (nums[mid] < target && target <= nums[r]) l = mid + 1;
            else r = mid - 1;
        }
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
  A[Compute mid] --> B{Left half sorted?}
  B -->|Yes| C{Target in left?}
  C -->|Yes| D[r=mid-1]
  C -->|No| E[l=mid+1]
  B -->|No| F{Target in right?}
  F -->|Yes| E
  F -->|No| D
  D --> A
  E --> A
```
