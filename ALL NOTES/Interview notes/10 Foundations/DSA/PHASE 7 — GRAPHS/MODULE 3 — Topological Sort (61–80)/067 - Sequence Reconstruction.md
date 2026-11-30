---
notion_page_id: 3f5db6aa-17a8-8172-830b-f47c7c9853d3
---
# 067 - Sequence Reconstruction

## Summary
Given sequences, determine if original sequence can be uniquely reconstructed.

## Core Idea
Topological sort with uniqueness check (only 1 node in queue at each step).

## Java Skeleton
```java
boolean sequenceReconstruction(int[] org, List<List<Integer>> seqs) {
    int n = org.length;
    Map<Integer, List<Integer>> g = new HashMap<>();
    Map<Integer, Integer> indeg = new HashMap<>();
    for (int x : org) { g.put(x, new ArrayList<>()); indeg.put(x, 0); }
    for (List<Integer> seq : seqs) {
        for (int i = 1; i < seq.size(); i++) {
            int u = seq.get(i-1), v = seq.get(i);
            g.get(u).add(v);
            indeg.put(v, indeg.get(v) + 1);
        }
    }
    Deque<Integer> q = new ArrayDeque<>();
    for (int x : indeg.keySet()) if (indeg.get(x) == 0) q.add(x);
    int idx = 0;
    while (!q.isEmpty()) {
        if (q.size() > 1) return false;
        int u = q.poll();
        if (idx >= n || org[idx++] != u) return false;
        for (int v : g.get(u)) {
            indeg.put(v, indeg.get(v) - 1);
            if (indeg.get(v) == 0) q.add(v);
        }
    }
    return idx == n;
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[queue size = 1] --> B[unique order]
```
