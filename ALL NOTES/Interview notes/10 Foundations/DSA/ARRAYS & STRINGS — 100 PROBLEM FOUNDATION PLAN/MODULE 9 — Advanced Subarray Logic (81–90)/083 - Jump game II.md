---
notion_page_id: 3f5db6aa-17a8-81e3-95e6-fa9f95066a70
---
# 083. Jump game II

## Summary
Find the minimum number of jumps to reach the end.

## Pattern
Greedy window expansion.

## Approach
Expand current jump range and count when you step beyond it.

## Step-by-Step
1. Track currentEnd and farthest.
2. For each index, update farthest.
3. When i reaches currentEnd, increment jumps and set currentEnd = farthest.

## Example
Input: [2,3,1,1,4]
Output: 2

## Code Skeleton (Java)
```java
int jump(int[] nums) {
    int jumps = 0, curEnd = 0, far = 0;
    for (int i = 0; i < nums.length - 1; i++) {
        far = Math.max(far, i + nums[i]);
        if (i == curEnd) {
            jumps++;
            curEnd = far;
        }
    }
    return jumps;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[curEnd=0, far=0] --> B[Scan i]
  B --> C[far = max(far, i+nums[i])]
  C --> D{i == curEnd?}
  D -->|Yes| E[jumps++, curEnd=far]
  D -->|No| F[Continue]
  E --> B
  F --> B
```
