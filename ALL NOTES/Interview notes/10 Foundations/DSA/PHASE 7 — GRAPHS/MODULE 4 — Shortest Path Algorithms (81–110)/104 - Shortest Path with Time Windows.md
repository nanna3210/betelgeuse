---
notion_page_id: 3f5db6aa-17a8-81b9-81f8-e53f6d5031f4
---
# 104 - Shortest Path with Time Windows

## Summary
Edges can be used only within certain time windows. Find earliest arrival.

## Core Idea
Dijkstra with time-dependent constraints.

## Java Skeleton (conceptual)
```java
// Use PQ storing (time, node). When relaxing edge, adjust to earliest valid time window.
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[edge window] --> B[adjust time]
```
