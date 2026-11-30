---
notion_page_id: 3f5db6aa-17a8-8164-863a-c984611d76d5
---
# 043 - Sudoku Solver

## Summary
Fill a 9x9 Sudoku board so each row, column, and 3x3 box is valid.

## Pattern
Backtracking with constraints.

## Approach
Try digits 1–9 in empty cells; validate with row/col/box checks.

## Step-by-Step
1. Find next empty cell.
2. Try digits 1..9 that are valid.
3. Place and recurse.
4. Backtrack if dead-end.

## Example
Input: partial board
Output: solved board

## Code Skeleton (Java)
```java
void solveSudoku(char[][] board) {
    backtrack(board);
}
```

## Complexity
- Time: Exponential
- Space: O(1) extra

## Diagram
```mermaid
flowchart TD
  A[empty cell] --> B[try digit]
  B --> C[recurse]
```
