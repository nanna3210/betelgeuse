---
notion_page_id: 3f5db6aa-17a8-81a5-8973-c725187ba9b9
---
# 023. Remove element

## Summary
Remove all occurrences of a value in-place and return new length.

## Pattern
Two pointers (write index).

## Approach
Write non-target elements forward.

## Step-by-Step
1. Set write = 0.
2. For each value, if not target, write it and increment write.
3. Return write.

## Example
Input: nums = [3,2,2,3], val = 3
Output length: 2

## Code Skeleton (Java)
```java
int removeElement(int[] nums, int val) {
    int write = 0;
    for (int x : nums) {
        if (x != val) nums[write++] = x;
    }
    return write;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[write=0] --> B[Scan array]
  B --> C{value != target?}
  C -->|Yes| D[nums[write]=value; write++]
  C -->|No| E[Skip]
  D --> B
  E --> B
```
