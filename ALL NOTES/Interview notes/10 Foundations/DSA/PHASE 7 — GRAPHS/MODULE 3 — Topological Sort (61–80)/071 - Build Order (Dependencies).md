---
notion_page_id: 3f5db6aa-17a8-810a-96a8-d9714f9cef85
---
# 071 - Build Order (Project Dependencies)

## Summary
Given a list of projects and dependencies, return a build order or detect a cycle.

## Core Idea
Topological sort (Kahn or DFS).

## Java Skeleton
```java
List<String> buildOrder(List<String> nodes, List<String[]> deps) {
    Map<String, List<String>> g = new HashMap<>();
    Map<String, Integer> indeg = new HashMap<>();
    for (String s : nodes) { g.put(s, new ArrayList<>()); indeg.put(s, 0); }
    for (String[] d : deps) {
        String u = d[0], v = d[1]; // u -> v
        g.get(u).add(v);
        indeg.put(v, indeg.get(v) + 1);
    }
    Deque<String> q = new ArrayDeque<>();
    for (String s : nodes) if (indeg.get(s) == 0) q.add(s);
    List<String> order = new ArrayList<>();
    while (!q.isEmpty()) {
        String u = q.poll(); order.add(u);
        for (String v : g.get(u)) {
            indeg.put(v, indeg.get(v) - 1);
            if (indeg.get(v) == 0) q.add(v);
        }
    }
    return order.size() == nodes.size() ? order : List.of();
}
```

## Complexity
Time: `O(V + E)`
Space: `O(V + E)`

## Diagram
```mermaid
flowchart TD
  A[dependencies] --> B[topo order]
```
