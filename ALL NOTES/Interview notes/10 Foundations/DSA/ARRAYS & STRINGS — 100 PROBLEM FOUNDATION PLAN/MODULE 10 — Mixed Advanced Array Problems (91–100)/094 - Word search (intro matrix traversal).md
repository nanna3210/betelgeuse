---
notion_page_id: 3f5db6aa-17a8-8177-96b7-fa75187139de
---
# 094. Word search (intro matrix traversal)

## Summary
Determine if a word exists in the grid by moving horizontally/vertically.

## Pattern
Backtracking / DFS.

## Approach
Try each cell as start and DFS with visited marking.

## Step-by-Step
1. For each cell, if it matches first char, start DFS.
2. DFS moves 4 directions, marking visited.
3. If all chars matched, return true.

## Example
Input: board = [["A","B","C","E"],["S","F","C","S"],["A","D","E","E"]], word = "ABCCED"
Output: true

## Code Skeleton (Java)
```java
boolean exist(char[][] board, String word) {
    int m = board.length, n = board[0].length;
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            if (dfs(board, word, i, j, 0)) return true;
        }
    }
    return false;
}

boolean dfs(char[][] b, String w, int i, int j, int k) {
    if (k == w.length()) return true;
    if (i < 0 || i >= b.length || j < 0 || j >= b[0].length || b[i][j] != w.charAt(k)) return false;
    char tmp = b[i][j];
    b[i][j] = '#';
    boolean found = dfs(b, w, i+1, j, k+1) || dfs(b, w, i-1, j, k+1) || dfs(b, w, i, j+1, k+1) || dfs(b, w, i, j-1, k+1);
    b[i][j] = tmp;
    return found;
}
```

## Complexity
- Time: O(m*n*4^L)
- Space: O(L)

## Diagram
```mermaid
flowchart LR
  A[Start at cell] --> B[DFS 4 dirs]
  B --> C{Word found?}
  C -->|Yes| D[Return true]
  C -->|No| E[Backtrack]
```
