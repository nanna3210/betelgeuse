---
notion_page_id: 3f5db6aa-17a8-8168-8e22-e4b08379a5df
---
# 036 - Word Ladder II

## Summary
Return all shortest transformation sequences from begin to end.

## Core Idea
BFS to build parent graph of shortest paths, then DFS backtrack to list sequences.

## Java Skeleton (conceptual)
```java
// BFS to build parents, DFS to collect paths.
```

## Complexity
Depends on number of paths.

## Diagram
```mermaid
flowchart TD
  A[BFS parents] --> B[DFS backtrack paths]
```
