---
notion_page_id: 3f5db6aa-17a8-81d7-8427-ea2962709352
---
# 041 - N-Queens

## Summary
Place n queens on an n×n board so no two attack each other.

## Pattern
Backtracking with column/diagonal constraints.

## Approach
Place queens row by row, tracking used columns and diagonals.

## Step-by-Step
1. If row == n, record board.
2. For each column, check if safe.
3. Place queen, mark constraints, recurse.
4. Backtrack.

## Example
Input: n=4
Output: 2 solutions

## Code Skeleton (Java)
```java
List<List<String>> solveNQueens(int n) {
    List<List<String>> res = new ArrayList<>();
    char[][] board = new char[n][n];
    for (char[] row : board) Arrays.fill(row, '.');
    boolean[] cols = new boolean[n];
    boolean[] d1 = new boolean[2*n];
    boolean[] d2 = new boolean[2*n];
    backtrack(0, n, board, cols, d1, d2, res);
    return res;
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[row] --> B[try col]
  B --> C[recurse]
```
