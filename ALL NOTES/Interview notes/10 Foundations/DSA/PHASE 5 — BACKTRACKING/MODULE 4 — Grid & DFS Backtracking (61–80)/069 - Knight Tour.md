---
notion_page_id: 3f5db6aa-17a8-817e-9152-cd1a53319c92
---
# 069 - Knight Tour

## Summary
Find a path for a knight that visits all cells exactly once.

## Pattern
Backtracking with move set.

## Approach
Try all 8 knight moves, backtrack on failure.

## Step-by-Step
1. Start from a cell.
2. Try all legal knight moves.
3. Mark visited and recurse.

## Example
Input: n=5
Output: path if exists

## Code Skeleton (Java)
```java
boolean knightTour(int[][] board, int r, int c, int move) {
    // try moves
    return false;
}
```

## Complexity
- Time: Exponential
- Space: O(n^2)

## Diagram
```mermaid
flowchart TD
  A[pos] --> B[try 8 moves]
```
