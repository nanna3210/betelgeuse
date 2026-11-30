---
notion_page_id: 3f5db6aa-17a8-8159-8701-ece92663db33
---
# 134 - Strongly Connected Components (Kosaraju)

## Summary
Find SCCs in a directed graph.

## Core Idea
Kosaraju: DFS order + reverse graph DFS.

## Java Skeleton
```java
// 1) DFS to push nodes by finish time.
// 2) Reverse graph.
// 3) DFS in reverse finish order to form SCCs.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[finish order] --> B[reverse DFS]
```
