---
notion_page_id: 3f5db6aa-17a8-8136-aac0-ec3e65037ba8
---
# 142 - Longest Cycle in Directed Graph

## Summary
Find length of the longest cycle in a directed graph.

## Core Idea
DFS with discovery time, track back edges in recursion stack.

## Java Skeleton
```java
// Use DFS with time array and stack marker.
```

## Complexity
Time: `O(V + E)`
Space: `O(V)`

## Diagram
```mermaid
flowchart TD
  A[DFS stack] --> B[cycle length]
```
