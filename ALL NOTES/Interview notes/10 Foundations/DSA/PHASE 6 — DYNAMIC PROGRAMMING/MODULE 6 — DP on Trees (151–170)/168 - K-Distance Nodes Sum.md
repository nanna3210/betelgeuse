---
notion_page_id: 3f5db6aa-17a8-81da-bbec-dff9821769c0
---
# 168 - Tree DP: K-Distance Nodes Sum

## Summary
Sum node values that are exactly distance K from every node (tree DP with rerooting).

## DP State
`down[u][d]` = sum at distance d in subtree.
`up[u][d]` = sum at distance d not in subtree.

## Idea
Use two passes to compute down and up arrays.

## Java Skeleton (conceptual)
```java
// Build adjacency list and compute down distances via DFS,
// then compute up distances via re-rooting.
```

## Complexity
Time: `O(n*K)`
Space: `O(n*K)`

## Diagram
```mermaid
flowchart TD
  A[down distances] --> B[up distances]
```
