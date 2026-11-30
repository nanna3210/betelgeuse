---
notion_page_id: 3f5db6aa-17a8-8188-88ec-cba7a649f867
---
# 078 - Maze with Keys and Doors (Backtracking)

## Summary
Find a path in a maze where keys unlock doors.

## Pattern
Backtracking with state.

## Approach
DFS with bitmask of keys; avoid revisiting states.

## Step-by-Step
1. Track position + keys mask.
2. If door and key missing, skip.
3. Recurse with updated mask.

## Example
Input: maze
Output: path exists

## Code Skeleton (Java)
```java
boolean dfs(int r, int c, int mask) {
    // stateful dfs
    return false;
}
```

## Complexity
- Time: O(m*n*2^k)
- Space: O(m*n*2^k)

## Diagram
```mermaid
flowchart TD
  A[state] --> B[move]
```
