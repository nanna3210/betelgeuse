---
notion_page_id: 3f5db6aa-17a8-819c-919d-deffc7ee8ad7
---
# 066. Sort array by parity

## Summary
Reorder array so all even elements come before odd elements.

## Pattern
Two pointers.

## Approach
Swap evens forward with odds from the end.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Move left until odd found, move right until even found.
3. Swap and continue.

## Example
Input: [3,1,2,4]
Output: [2,4,3,1]

## Code Skeleton (Java)
```java
int[] sortArrayByParity(int[] nums) {
    int l = 0, r = nums.length - 1;
    while (l < r) {
        if (nums[l] % 2 == 0) l++;
        else if (nums[r] % 2 == 1) r--;
        else { int tmp = nums[l]; nums[l] = nums[r]; nums[r] = tmp; l++; r--; }
    }
    return nums;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B{nums[l] even?}
  B -->|Yes| C[l++]
  B -->|No| D{nums[r] odd?}
  D -->|Yes| E[r--]
  D -->|No| F[Swap l/r]
  C --> A
  E --> A
  F --> A
```
