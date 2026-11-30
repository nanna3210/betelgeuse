---
notion_page_id: 3f5db6aa-17a8-81ff-a465-d82e19c491cf
---
# 037. Subarray product less than k

## Summary
Count subarrays where product < k.

## Pattern
Sliding window with product.

## Approach
Expand right, shrink left while product >= k.

## Step-by-Step
1. If k <= 1 return 0.
2. Expand right and multiply.
3. While product >= k, divide by nums[left] and move left.
4. Add window size to count.

## Example
Input: nums = [10,5,2,6], k = 100
Output: 8

## Code Skeleton (Java)
```java
int numSubarrayProductLessThanK(int[] nums, int k) {
    if (k <= 1) return 0;
    int left = 0, prod = 1, count = 0;
    for (int right = 0; right < nums.length; right++) {
        prod *= nums[right];
        while (prod >= k) prod /= nums[left++];
        count += right - left + 1;
    }
    return count;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Expand right] --> B[prod *= nums[right]]
  B --> C{prod >= k?}
  C -->|Yes| D[prod /= nums[left]; left++]
  C -->|No| E[Add window size]
  D --> C
  E --> A
```
