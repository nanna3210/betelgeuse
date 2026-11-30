---
notion_page_id: 3f5db6aa-17a8-81c6-967e-d802ddad147f
---
# 051 - Solve Crossword (Backtracking)

## Summary
Fill a crossword grid using a list of words.

## Pattern
Backtracking with placement constraints.

## Approach
Try to place each word in valid slots; backtrack on failure.

## Step-by-Step
1. Find next empty slot.
2. Try each word that fits.
3. Place, recurse, then undo.

## Example
Input: grid + words
Output: filled grid

## Code Skeleton (Java)
```java
boolean solve(char[][] grid, List<String> words) {
    // choose slot, try words
    return true;
}
```

## Complexity
- Time: Exponential
- Space: O(grid)

## Diagram
```mermaid
flowchart TD
  A[slot] --> B[try word]
  B --> C[recurse]
```
