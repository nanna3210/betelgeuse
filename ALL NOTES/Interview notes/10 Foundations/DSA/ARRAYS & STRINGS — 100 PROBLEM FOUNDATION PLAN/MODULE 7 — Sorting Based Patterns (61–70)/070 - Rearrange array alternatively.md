---
notion_page_id: 3f5db6aa-17a8-8166-b674-e05fdb2f1caa
---
# 070. Rearrange array alternatively

## Summary
Rearrange sorted array in max/min order alternately.

## Pattern
Two pointers (largest/smallest).

## Approach
Use two pointers at ends; pick max, then min, alternating.

## Step-by-Step
1. Sort array (if not sorted).
2. Set left = 0, right = n-1.
3. Append nums[right], nums[left] alternately.

## Example
Input: [1,2,3,4,5,6]
Output: [6,1,5,2,4,3]

## Code Skeleton (Java)
```java
int[] rearrangeAlternately(int[] nums) {
    Arrays.sort(nums);
    int n = nums.length;
    int[] res = new int[n];
    int l = 0, r = n - 1, idx = 0;
    while (l <= r) {
        if (l != r) { res[idx++] = nums[r--]; res[idx++] = nums[l++]; }
        else res[idx++] = nums[l++];
    }
    return res;
}
```

## Complexity
- Time: O(n log n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[Pick nums[r]]
  B --> C[Pick nums[l]]
  C --> D{l <= r?}
  D -->|Yes| B
  D -->|No| E[Done]
```
