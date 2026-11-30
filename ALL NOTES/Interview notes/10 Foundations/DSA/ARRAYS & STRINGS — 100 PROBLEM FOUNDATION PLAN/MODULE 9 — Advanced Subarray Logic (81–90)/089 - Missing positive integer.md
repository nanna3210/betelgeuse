---
notion_page_id: 3f5db6aa-17a8-8175-b5f6-da235ecd7554
---
# 089. Missing positive integer

## Summary
Find the smallest missing positive integer.

## Pattern
Index placement (cyclic sort idea).

## Approach
Place each number x in position x-1 if within range.

## Step-by-Step
1. For each i, while nums[i] in [1,n] and nums[i] != nums[nums[i]-1], swap.
2. Scan array; first index i where nums[i] != i+1 is answer.
3. If all match, answer is n+1.

## Example
Input: [3,4,-1,1]
Output: 2

## Code Skeleton (Java)
```java
int firstMissingPositive(int[] nums) {
    int n = nums.length;
    for (int i = 0; i < n; i++) {
        while (nums[i] >= 1 && nums[i] <= n && nums[i] != nums[nums[i]-1]) {
            int tmp = nums[i];
            nums[i] = nums[tmp-1];
            nums[tmp-1] = tmp;
        }
    }
    for (int i = 0; i < n; i++) {
        if (nums[i] != i + 1) return i + 1;
    }
    return n + 1;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Place nums[i] at index x-1] --> B[Scan for first mismatch]
  B --> C[Return answer]
```
