---
notion_page_id: 3f5db6aa-17a8-81aa-a136-f73e85a64a20
---
# 096 - Combination Lock (Backtracking)

## Summary
Try combinations to open a lock with constraints.

## Pattern
Backtracking / DFS.

## Approach
Generate combinations and prune invalid states.

## Step-by-Step
1. Start from "0000".
2. Try turning each wheel.
3. Avoid deadends.

## Example
Input: deadends, target
Output: steps or paths

## Code Skeleton (Java)
```java
int openLock(String[] deadends, String target) {
    // DFS/BFS
    return 0;
}
```

## Complexity
- Time: O(10^4)
- Space: O(10^4)

## Diagram
```mermaid
flowchart TD
  A[state] --> B[next]
```
