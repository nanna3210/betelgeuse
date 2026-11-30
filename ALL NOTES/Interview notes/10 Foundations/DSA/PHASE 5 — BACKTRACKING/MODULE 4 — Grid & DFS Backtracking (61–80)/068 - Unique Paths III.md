---
notion_page_id: 3f5db6aa-17a8-8157-a111-efed054daf5e
---
# 068 - Unique Paths III

## Summary
Count paths that visit every empty cell exactly once from start to end.

## Pattern
Backtracking grid DFS.

## Approach
DFS from start, count steps, validate at end.

## Step-by-Step
1. Count empty cells.
2. DFS, decrement count.
3. If end reached and count == -1, count path.

## Example
Input: grid
Output: number of paths

## Code Skeleton (Java)
```java
int uniquePathsIII(int[][] grid) {
    // backtrack with remaining count
    return 0;
}
```

## Complexity
- Time: Exponential
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[DFS with count]
```
