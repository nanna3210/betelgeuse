---
notion_page_id: 3f5db6aa-17a8-81b9-8c93-dec2702fda00
---
# 065 - Rotten Oranges

## Summary
Find minimum time for all oranges to rot using BFS.

## Pattern
Multi-source BFS.

## Approach
Push all rotten oranges initially; BFS level by level.

## Step-by-Step
1. Add all rotten to queue.
2. BFS by levels, rotting neighbors.
3. If fresh remains, return -1.

## Example
Input: grid
Output: minutes

## Code Skeleton (Java)
```java
int orangesRotting(int[][] grid) {
    // BFS level order
    return 0;
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[All rotten] --> B[BFS levels]
```
