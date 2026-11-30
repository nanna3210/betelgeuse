---
notion_page_id: 3f5db6aa-17a8-81c9-8d7a-f3e92bea6a09
---
# 077 - Grid Word Search (All Paths)

## Summary
Find all paths that form a word in a grid.

## Pattern
Backtracking DFS.

## Approach
DFS from each start; collect all full paths.

## Step-by-Step
1. Start from each cell matching first char.
2. DFS with path tracking.
3. Record valid paths.

## Example
Input: grid, word
Output: list of paths

## Code Skeleton (Java)
```java
void findAllPaths(char[][] grid, String word, int r, int c, int idx, List<List<int[]>> res) {
    // dfs with path list
}
```

## Complexity
- Time: O(m*n*4^L)
- Space: O(L)

## Diagram
```mermaid
flowchart TD
  A[start] --> B[DFS collect]
```
