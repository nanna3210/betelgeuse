---
notion_page_id: 3f5db6aa-17a8-815d-8d53-d5be31d35f54
---
# 098. Valid Sudoku

## Summary
Check if a Sudoku board is valid.

## Pattern
Hash sets for rows, cols, boxes.

## Approach
Track seen digits in each row, column, and sub-box.

## Step-by-Step
1. For each cell, if digit, check row/col/box sets.
2. If already seen, return false.
3. Otherwise add to sets.

## Example
Input: (partial board)
Output: true/false

## Code Skeleton (Java)
```java
boolean isValidSudoku(char[][] board) {
    Set<String> seen = new HashSet<>();
    for (int i = 0; i < 9; i++) {
        for (int j = 0; j < 9; j++) {
            char c = board[i][j];
            if (c == '.') continue;
            if (!seen.add(c + " in row " + i) ||
                !seen.add(c + " in col " + j) ||
                !seen.add(c + " in box " + (i/3) + "-" + (j/3))) return false;
        }
    }
    return true;
}
```

## Complexity
- Time: O(1) (fixed 9x9)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Scan board] --> B[Check row/col/box]
  B --> C{Duplicate?}
  C -->|Yes| D[Return false]
  C -->|No| E[Continue]
```
