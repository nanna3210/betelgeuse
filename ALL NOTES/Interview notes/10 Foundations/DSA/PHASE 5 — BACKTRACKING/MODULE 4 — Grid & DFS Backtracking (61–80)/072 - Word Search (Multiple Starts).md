---
notion_page_id: 3f5db6aa-17a8-8121-a083-c71ab3f1320b
---
# 072 - Word Search (Multiple Starts)

## Summary
Find if a word exists when starting from any matching cell.

## Pattern
Backtracking DFS.

## Approach
Try DFS from each cell that matches first char.

## Step-by-Step
1. For each cell matching first char, DFS.
2. Mark visited, explore 4 directions.
3. Backtrack.

## Example
Input: board, word
Output: true/false

## Code Skeleton (Java)
```java
boolean exist(char[][] board, String word) {
    for (int i = 0; i < board.length; i++)
        for (int j = 0; j < board[0].length; j++)
            if (dfs(board, word, i, j, 0)) return true;
    return false;
}
```

## Complexity
- Time: O(m*n*4^L)
- Space: O(L)

## Diagram
```mermaid
flowchart TD
  A[start cell] --> B[DFS]
```
