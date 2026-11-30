---
notion_page_id: 3f5db6aa-17a8-8108-8473-eab3465c3518
---
# 042 - N-Queens II

## Summary
Count the number of valid N-Queens solutions.

## Pattern
Backtracking with counting.

## Approach
Same as N-Queens, but increment count instead of storing boards.

## Step-by-Step
1. If row==n, count++.
2. Try each safe column.
3. Recurse and backtrack.

## Example
Input: n=4
Output: 2

## Code Skeleton (Java)
```java
int totalNQueens(int n) {
    boolean[] cols = new boolean[n];
    boolean[] d1 = new boolean[2*n];
    boolean[] d2 = new boolean[2*n];
    return backtrack(0, n, cols, d1, d2);
}
```

## Complexity
- Time: O(n!)
- Space: O(n)

## Diagram
```mermaid
flowchart TD
  A[row] --> B[place]
  B --> C[count]
```
