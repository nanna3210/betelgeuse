# 032. Minimum size subarray sum

## Summary
Find minimal length of a contiguous subarray with sum >= target.

## Pattern
Sliding window (variable size).

## Approach
Expand right to reach target, shrink left to minimize window.

## Step-by-Step
1. left = 0, sum = 0, best = infinity.
2. Expand right, add nums[right].
3. While sum >= target: update best and shrink left.
4. Return best or 0 if none.

## Example
Input: target = 7, nums = [2,3,1,2,4,3]
Output: 2

## Code Skeleton (Java)
```java
int minSubArrayLen(int target, int[] nums) {
    int left = 0, sum = 0, best = Integer.MAX_VALUE;
    for (int right = 0; right < nums.length; right++) {
        sum += nums[right];
        while (sum >= target) {
            best = Math.min(best, right - left + 1);
            sum -= nums[left++];
        }
    }
    return best == Integer.MAX_VALUE ? 0 : best;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Expand right] --> B[sum += nums[right]]
  B --> C{sum >= target?}
  C -->|Yes| D[Shrink left, update best]
  C -->|No| E[Move right]
  D --> C
```
