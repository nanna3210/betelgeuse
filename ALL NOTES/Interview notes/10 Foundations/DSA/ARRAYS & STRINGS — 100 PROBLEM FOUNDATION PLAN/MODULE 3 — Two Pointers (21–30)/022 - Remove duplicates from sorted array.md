---
notion_page_id: 3f5db6aa-17a8-8153-91d9-d4537916c509
---
# 022. Remove duplicates from sorted array

## Summary
Remove duplicates in-place and return the new length.

## Pattern
Two pointers (slow/fast).

## Approach
Slow pointer tracks last unique element; fast scans ahead.

## Step-by-Step
1. Set slow = 0.
2. For fast from 1..n-1: if nums[fast] != nums[slow], increment slow and copy.
3. Return slow + 1.

## Example
Input: [0,0,1,1,1,2,2,3,3,4]
Output length: 5

## Code Skeleton (Java)
```java
int removeDuplicates(int[] nums) {
    if (nums.length == 0) return 0;
    int slow = 0;
    for (int fast = 1; fast < nums.length; fast++) {
        if (nums[fast] != nums[slow]) {
            slow++;
            nums[slow] = nums[fast];
        }
    }
    return slow + 1;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[slow=0] --> B[fast scan]
  B --> C{nums[fast] != nums[slow]?}
  C -->|Yes| D[slow++, copy]
  C -->|No| E[Skip]
  D --> B
  E --> B
```
