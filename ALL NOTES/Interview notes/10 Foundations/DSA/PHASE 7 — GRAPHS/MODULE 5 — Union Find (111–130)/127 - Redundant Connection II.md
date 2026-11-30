---
notion_page_id: 3f5db6aa-17a8-8159-8826-c42cec74f2fd
---
# 127 - Redundant Connection II

## Summary
Directed graph with one extra edge. Find edge to remove to make rooted tree.

## Core Idea
Handle two-parent case and cycle case using DSU.

## Java Skeleton (conceptual)
```java
// Use indegree tracking + DSU to decide which edge to remove.
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[check two-parent] --> B[cycle case]
```
