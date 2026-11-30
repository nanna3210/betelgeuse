---
notion_page_id: 3f5db6aa-17a8-815f-8671-ddbf4a5ce7bf
---
# 136 - Reconstruct Itinerary

## Summary
Given flights, reconstruct itinerary in lexical order using all tickets.

## Core Idea
Hierholzer on graph with min-heap for lexical order.

## Java Skeleton
```java
List<String> findItinerary(List<List<String>> tickets) {
    Map<String, PriorityQueue<String>> g = new HashMap<>();
    for (List<String> t : tickets) {
        g.computeIfAbsent(t.get(0), k -> new PriorityQueue<>()).add(t.get(1));
    }
    List<String> res = new ArrayList<>();
    dfs("JFK", g, res);
    Collections.reverse(res);
    return res;
}

void dfs(String u, Map<String, PriorityQueue<String>> g, List<String> res) {
    PriorityQueue<String> pq = g.get(u);
    while (pq != null && !pq.isEmpty()) {
        dfs(pq.poll(), g, res);
    }
    res.add(u);
}
```

## Complexity
Time: `O(E log E)`
Space: `O(E)`

## Diagram
```mermaid
flowchart TD
  A[lex edges] --> B[Hierholzer]
```
