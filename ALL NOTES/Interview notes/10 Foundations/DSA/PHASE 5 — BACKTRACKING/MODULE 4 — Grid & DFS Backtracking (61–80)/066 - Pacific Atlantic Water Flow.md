---
notion_page_id: 3f5db6aa-17a8-813c-9fcc-da1d63900071
---
# 066 - Pacific Atlantic Water Flow

## Summary
Find cells that can flow to both oceans.

## Pattern
Reverse DFS/BFS from borders.

## Approach
DFS from Pacific borders and Atlantic borders, then intersect.

## Step-by-Step
1. DFS from Pacific edges.
2. DFS from Atlantic edges.
3. Collect cells reachable by both.

## Example
Input: heights
Output: list of cells

## Code Skeleton (Java)
```java
List<List<Integer>> pacificAtlantic(int[][] heights) {
    // dfs from borders
    return new ArrayList<>();
}
```

## Complexity
- Time: O(m*n)
- Space: O(m*n)

## Diagram
```mermaid
flowchart TD
  A[Pacific DFS] --> B[Atlantic DFS]
```
