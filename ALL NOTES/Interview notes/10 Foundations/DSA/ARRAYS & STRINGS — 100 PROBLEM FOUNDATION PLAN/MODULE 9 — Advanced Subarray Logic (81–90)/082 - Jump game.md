---
notion_page_id: 3f5db6aa-17a8-81ca-9699-c016de7219c2
---
# 082. Jump game

## Summary
Determine if you can reach the last index.

## Pattern
Greedy reachability.

## Approach
Track farthest reachable index so far.

## Step-by-Step
1. Initialize farthest = 0.
2. For each index i, if i > farthest, return false.
3. Update farthest = max(farthest, i + nums[i]).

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
  A[far=0] --> B[Scan i]
  B --> C{i > far?}
  C -->|Yes| D[Return false]
  C -->|No| E[Update far]
  E --> B
```
