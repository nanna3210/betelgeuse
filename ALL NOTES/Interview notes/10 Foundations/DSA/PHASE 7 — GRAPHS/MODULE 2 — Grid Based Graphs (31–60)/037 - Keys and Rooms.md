---
notion_page_id: 3f5db6aa-17a8-81b3-bcf7-e0d0e9fd37b6
---
# 037 - Keys and Rooms

## Summary
Rooms contain keys to other rooms. Determine if all rooms can be visited.

## Core Idea
Graph traversal starting from room 0.

## Java Skeleton
```java
boolean canVisitAllRooms(List<List<Integer>> rooms) {
    int n = rooms.size();
    boolean[] vis = new boolean[n];
    Deque<Integer> dq = new ArrayDeque<>();
    dq.add(0); vis[0] = true;
    while (!dq.isEmpty()) {
        int u = dq.poll();
        for (int v : rooms.get(u)) if (!vis[v]) { vis[v] = true; dq.add(v); }
    }
    for (boolean v : vis) if (!v) return false;
    return true;
}
```

## Complexity
Time: `O(n + keys)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[room 0] --> B[collect keys]
```
