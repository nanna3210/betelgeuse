---
notion_page_id: 3f5db6aa-17a8-819c-8a0c-d7dc45748c16
---
# 017 - Jump Game II

## Summary
Minimum jumps to reach the end.

## Pattern
Greedy (range expansion).

## Approach
Track current jump end and farthest reach.

## Step-by-Step
1. For i to n-2: update far.
2. If i==curEnd, jumps++, curEnd=far.

## Example
Input: [2,3,1,1,4]
Output: 2

## Code Skeleton (Java)
```java
int jump(int[] nums) {
    int jumps = 0, curEnd = 0, far = 0;
    for (int i = 0; i < nums.length - 1; i++) {
        far = Math.max(far, i + nums[i]);
        if (i == curEnd) { jumps++; curEnd = far; }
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
  A[curEnd] --> B[update far]
  B --> C[i==curEnd?]
  C --> D[jumps++]
```
