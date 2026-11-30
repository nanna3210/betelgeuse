---
notion_page_id: 3f5db6aa-17a8-81ec-bd1f-cd23eb59c3ee
---
# 065 - Parallel Courses

## Summary
Given course prerequisites, return minimum semesters to complete all courses.

## Core Idea
Topological BFS with level counting.

## Java Skeleton
```java
int minimumSemesters(int n, int[][] rel) {
    List<Integer>[] g = new ArrayList[n+1];
    int[] indeg = new int[n+1];
    for (int i = 1; i <= n; i++) g[i] = new ArrayList<>();
    for (int[] e : rel) { g[e[0]].add(e[1]); indeg[e[1]]++; }
    Deque<Integer> q = new ArrayDeque<>();
    for (int i = 1; i <= n; i++) if (indeg[i] == 0) q.add(i);
    int sem = 0, count = 0;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int u = q.poll(); count++;
            for (int v : g[u]) if (--indeg[v] == 0) q.add(v);
        }
        sem++;
    }
    return count == n ? sem : -1;
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[level = semester] --> B[count]
```
