---
notion_page_id: 3f5db6aa-17a8-8188-b536-d539aa209568
---
# 084 - Minimum Effort Path

## Summary
Minimize the maximum height difference along a path.

## Core Idea
Dijkstra with edge cost = max so far.

## Java Skeleton
```java
// Same as DP grid in Module 2 (Minimum Effort Path).
```

## Complexity
Time: `O(m*n log(m*n))`
Space: `O(m*n)`

## Diagram
```mermaid
flowchart TD
  A[path] --> B[max edge cost]
```
