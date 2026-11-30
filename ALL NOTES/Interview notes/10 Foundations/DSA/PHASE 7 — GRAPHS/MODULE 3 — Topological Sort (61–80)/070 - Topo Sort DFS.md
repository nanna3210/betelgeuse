---
notion_page_id: 3f5db6aa-17a8-8102-931b-f483706aabb9
---
# 070 - Topo Sort using DFS

## Summary
Return a topological ordering using DFS postorder.

## Java Skeleton
```java
int[] topoDFS(int n, int[][] edges) {
    List<Integer>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int[] e : edges) g[e[0]].add(e[1]);
    boolean[] vis = new boolean[n];
    Deque<Integer> st = new ArrayDeque<>();
    for (int i = 0; i < n; i++) if (!vis[i]) dfs(i, g, vis, st);
    int[] order = new int[n];
    int idx = 0;
    while (!st.isEmpty()) order[idx++] = st.pollFirst();
    return order;
}

void dfs(int u, List<Integer>[] g, boolean[] vis, Deque<Integer> st) {
    vis[u] = true;
    for (int v : g[u]) if (!vis[v]) dfs(v, g, vis, st);
    st.addFirst(u);
}
```

## Complexity
Time: `O(n + m)`
Space: `O(n + m)`

## Diagram
```mermaid
flowchart TD
  A[DFS] --> B[postorder stack]
```
