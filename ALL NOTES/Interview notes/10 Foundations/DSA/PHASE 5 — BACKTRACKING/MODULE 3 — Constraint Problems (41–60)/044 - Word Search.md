---
notion_page_id: 3f5db6aa-17a8-8186-9c96-ef2ed2a7b31b
---
# 044 - Word Search

## Summary
Check if a word exists in a grid by moving horizontally/vertically.

## Pattern
Backtracking / DFS.

## Approach
Start from any matching cell and DFS with visited marking.

## Step-by-Step
1. For each cell, if char matches, DFS.
2. Mark visited and explore 4 directions.
3. Backtrack if not matched.

## Example
Input: board, word="ABCCED"
Output: true

## Code Skeleton (Java)
```java
boolean exist(char[][] board, String word) {
    int m = board.length, n = board[0].length;
    for (int i = 0; i < m; i++)
        for (int j = 0; j < n; j++)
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
  A[start] --> B[DFS]
```
