---
notion_page_id: 3f5db6aa-17a8-81c6-b26d-ffb570dfd5e4
---
# 054 - Minimum Steps to Exit with Keys (Grid BFS)

## Summary
Find shortest path from start to exit with keys/locks constraints.

## Core Idea
BFS with state (r,c,keysMask).

## Java Skeleton
```java
// Same approach as shortest path to collect keys.
```

## Complexity
Time: `O(m*n*2^k)`
Space: `O(m*n*2^k)`

## Diagram
```mermaid
flowchart TD
  A[state] --> B[BFS]
```
