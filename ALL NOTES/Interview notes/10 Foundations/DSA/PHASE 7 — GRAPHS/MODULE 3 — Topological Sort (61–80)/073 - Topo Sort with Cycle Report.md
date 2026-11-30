---
notion_page_id: 3f5db6aa-17a8-816b-924a-c1ea54471478
---
# 073 - Topological Sort with Cycle Report

## Summary
Return a topological order if possible, else return a cycle.

## Core Idea
DFS with recursion stack to extract cycle.

## Java Skeleton (conceptual)
```java
// Use DFS parent array and recursion stack to extract cycle path.
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[DFS stack] --> B[cycle extraction]
```
