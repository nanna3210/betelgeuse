---
notion_page_id: 3f5db6aa-17a8-81c2-8432-cf52f9b74834
---
# 016 - Jump Game

## Summary
Check if you can reach the last index.

## Pattern
Greedy / DP.

## Approach
Track farthest reachable position.

## Step-by-Step
1. far=0
2. For i from 0..n-1: if i>far return false; far=max(far, i+nums[i]).
3. Return true.

## Example
Input: [2,3,1,1,4]
Output: true

## Code Skeleton (Java)
```java
boolean canJump(int[] nums) {
    int far = 0;
    for (int i = 0; i < nums.length; i++) {
        if (i > far) return false;
        far = Math.max(far, i + nums[i]);
    }
    return true;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[far=0] --> B[scan i]
  B --> C[update far]
```
