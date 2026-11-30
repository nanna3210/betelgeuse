---
notion_page_id: 3f5db6aa-17a8-813f-9999-d834748af936
---
# 145 - Min Cut

## Summary
Find minimum s-t cut after computing max flow.

## Core Idea
After max flow, nodes reachable from source in residual graph form cut.

## Java Skeleton
```java
// BFS on residual graph after max flow.
```

## Complexity
Time: depends on max flow.
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[max flow] --> B[reachable set = cut]
```
