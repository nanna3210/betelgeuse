---
notion_page_id: 3f5db6aa-17a8-817b-a2a2-fb4f1825574d
---
# 031. Maximum sum subarray of size k

## Summary
Find the maximum sum of any subarray of fixed size k.

## Pattern
Sliding window (fixed size).

## Approach
Compute sum of first k elements, then slide window by removing leftmost and adding next element.

## Step-by-Step
1. Sum first k elements.
2. Set best = sum.
3. For i from k to n-1: sum += nums[i] - nums[i-k].
4. Update best each time.

## Example
Input: nums = [2,1,5,1,3,2], k = 3
Output: 9

## Code Skeleton (Java)
```java
int maxSumSubarray(int[] nums, int k) {
    int sum = 0;
    for (int i = 0; i < k; i++) sum += nums[i];
    int best = sum;
    for (int i = k; i < nums.length; i++) {
        sum += nums[i] - nums[i - k];
        best = Math.max(best, sum);
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Sum first k] --> B[Slide window]
  B --> C[sum += nums[i] - nums[i-k]]
  C --> D[Update best]
  D --> E{More elements?}
  E -->|Yes| B
  E -->|No| F[Return best]
```
