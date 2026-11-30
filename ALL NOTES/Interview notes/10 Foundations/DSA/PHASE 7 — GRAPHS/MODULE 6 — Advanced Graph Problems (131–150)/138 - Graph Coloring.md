---
notion_page_id: 3f5db6aa-17a8-816c-9cf0-e980504c02e8
---
# 138 - Graph Coloring

## Summary
Assign colors to nodes so adjacent nodes differ. Find if k-coloring possible.

## Core Idea
Backtracking or BFS for bipartite if k=2.

## Java Skeleton (conceptual)
```java
// Use backtracking with pruning for k-coloring.
```

## Complexity
Time: exponential in worst case.

## Diagram
```mermaid
flowchart TD
  A[assign color] --> B[check conflict]
```
