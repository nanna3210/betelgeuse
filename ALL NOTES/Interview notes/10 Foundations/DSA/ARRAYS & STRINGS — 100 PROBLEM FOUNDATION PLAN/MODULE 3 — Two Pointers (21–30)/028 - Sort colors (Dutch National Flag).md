---
notion_page_id: 3f5db6aa-17a8-8163-a0aa-dc53a82502ef
---
# 028. Sort colors (Dutch National Flag)

## Summary
Sort an array of 0s, 1s, and 2s in one pass.

## Pattern
Dutch National Flag (three pointers).

## Approach
Use low, mid, high pointers to partition 0s,1s,2s.

## Step-by-Step
1. low = 0, mid = 0, high = n-1.
2. If nums[mid]==0 swap with low, low++, mid++.
3. If nums[mid]==1 mid++.
4. If nums[mid]==2 swap with high, high--.

## Example
Input: [2,0,2,1,1,0]
Output: [0,0,1,1,2,2]

## Code Skeleton (Java)
```java
void sortColors(int[] nums) {
    int low = 0, mid = 0, high = nums.length - 1;
    while (mid <= high) {
        if (nums[mid] == 0) {
            int tmp = nums[low]; nums[low] = nums[mid]; nums[mid] = tmp;
            low++; mid++;
        } else if (nums[mid] == 1) {
            mid++;
        } else {
            int tmp = nums[high]; nums[high] = nums[mid]; nums[mid] = tmp;
            high--;
        }
    }
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[low, mid, high] --> B{nums[mid]?}
  B -->|0| C[Swap low/mid; low++; mid++]
  B -->|1| D[mid++]
  B -->|2| E[Swap mid/high; high--]
  C --> B
  D --> B
  E --> B
```
