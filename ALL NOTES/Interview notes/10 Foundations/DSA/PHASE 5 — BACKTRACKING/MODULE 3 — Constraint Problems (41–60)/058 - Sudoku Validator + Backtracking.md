---
notion_page_id: 3f5db6aa-17a8-81e5-886d-dd53117c5389
---
# 058 - Sudoku Validator + Backtracking

## Summary
Validate and solve Sudoku with backtracking.

## Pattern
Backtracking + constraint checking.

## Approach
Check if placement is valid then recurse.

## Step-by-Step
1. Find empty cell.
2. Try 1..9 if valid.
3. Recurse and backtrack.

## Example
Input: board
Output: solved

## Code Skeleton (Java)
```java
boolean solve(char[][] board) {
    // similar to Sudoku Solver
    return true;
}
```

## Complexity
- Time: Exponential
- Space: O(1)

## Diagram
```mermaid
flowchart TD
  A[empty] --> B[try digit]
```
