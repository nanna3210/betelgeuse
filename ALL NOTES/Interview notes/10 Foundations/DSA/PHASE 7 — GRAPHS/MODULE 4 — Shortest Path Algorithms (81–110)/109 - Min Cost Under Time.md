---
notion_page_id: 3f5db6aa-17a8-81cd-bb37-f0bca54e5862
---
# 109 - Minimum Cost to Reach Destination (Time + Cost)

## Summary
Given time and cost per edge, minimize cost under max time.

## Core Idea
Dijkstra on (node,time) or DP on time.

## Java Skeleton
```java
// Same as min cost with time constraint.
```

## Complexity
Time: `O(E * maxTime log(V*maxTime))`
Space: `O(V*maxTime)`

## Diagram
```mermaid
flowchart TD
  A[node,time] --> B[relax]
```
