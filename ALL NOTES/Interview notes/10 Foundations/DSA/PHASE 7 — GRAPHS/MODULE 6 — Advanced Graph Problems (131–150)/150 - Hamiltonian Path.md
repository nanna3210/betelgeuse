---
notion_page_id: 3f5db6aa-17a8-8129-8ac6-c4a0cc5d25bb
---
# 150 - Hamiltonian Path (Backtracking)

## Summary
Determine if graph has Hamiltonian path.

## Core Idea
Backtracking with pruning.

## Java Skeleton
```java
boolean hasHamiltonianPath(int n, List<Integer>[] g) {
    boolean[] vis = new boolean[n];
    for (int i = 0; i < n; i++) {
        if (dfs(i, 1, n, g, vis)) return true;
    }
    return false;
}

boolean dfs(int u, int count, int n, List<Integer>[] g, boolean[] vis) {
    if (count == n) return true;
    vis[u] = true;
    for (int v : g[u]) if (!vis[v]) {
        if (dfs(v, count+1, n, g, vis)) return true;
    }
    vis[u] = false;
    return false;
}
```

## Complexity
Exponential.

## Diagram
```mermaid
flowchart TD
  A[backtrack] --> B[visit all nodes?]
```
