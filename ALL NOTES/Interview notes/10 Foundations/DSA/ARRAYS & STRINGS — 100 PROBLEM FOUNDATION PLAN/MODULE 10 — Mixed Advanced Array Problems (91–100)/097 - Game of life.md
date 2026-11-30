---
notion_page_id: 3f5db6aa-17a8-818f-b052-c90f0cb97286
---
# 097. Game of life

## Summary
Update the board to the next state in Conway's Game of Life.

## Pattern
In-place state encoding.

## Approach
Use temporary markers to represent transitions.

## Step-by-Step
1. For each cell, count live neighbors.
2. Mark cells that die or become alive with temporary values.
3. Convert markers to final values.

## Example
Input:
[ [0,1,0],
  [0,0,1],
  [1,1,1],
  [0,0,0] ]
Output:
[ [0,0,0],
  [1,0,1],
  [0,1,1],
  [0,1,0] ]

## Code Skeleton (Java)
```java
void gameOfLife(int[][] board) {
    int m = board.length, n = board[0].length;
    int[] dirs = {-1, 0, 1};
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            int live = 0;
            for (int dx : dirs) {
                for (int dy : dirs) {
                    if (dx == 0 && dy == 0) continue;
                    int x = i + dx, y = j + dy;
                    if (x >= 0 && x < m && y >= 0 && y < n && Math.abs(board[x][y]) == 1) live++;
                }
            }
            if (board[i][j] == 1 && (live < 2 || live > 3)) board[i][j] = -1;
            if (board[i][j] == 0 && live == 3) board[i][j] = 2;
        }
    }
    for (int i = 0; i < m; i++) {
        for (int j = 0; j < n; j++) {
            if (board[i][j] > 0) board[i][j] = 1;
            else board[i][j] = 0;
        }
    }
}
```

## Complexity
- Time: O(m*n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Count live neighbors] --> B[Mark transitions]
  B --> C[Finalize states]
```
