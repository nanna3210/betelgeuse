---
notion_page_id: 3f5db6aa-17a8-818b-a0c1-e9a6bba5b1a4
---
# 073 - Word Search with Obstacles

## Summary
Find word path while treating certain cells as blocked.

## Pattern
Backtracking DFS.

## Approach
Skip blocked cells while searching.

## Step-by-Step
1. Check cell validity (not blocked).
2. DFS with visited tracking.

## Example
Input: board, blocked set, word
Output: true/false

## Code Skeleton (Java)
```java
boolean dfs(char[][] board, int r, int c, String word, int idx) {
    if (!valid(r, c)) return false;
    // check char, mark, recurse
    return false;
}
```

## Complexity
- Time: O(m*n*4^L)
- Space: O(L)

## Diagram
```mermaid
flowchart TD
  A[valid cell?] --> B[DFS]
```
