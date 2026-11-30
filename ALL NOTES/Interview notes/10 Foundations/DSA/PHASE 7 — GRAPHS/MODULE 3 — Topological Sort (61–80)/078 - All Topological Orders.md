---
notion_page_id: 3f5db6aa-17a8-81c7-a393-f160df68c413
---
# 078 - Find All Topological Orders (Small DAG)

## Summary
Enumerate all valid topo orders (backtracking with indegree).

## Core Idea
Pick any node with indegree 0, recurse, backtrack.

## Java Skeleton
```java
void allTopos(List<Integer>[] g, int[] indeg, List<Integer> path, List<List<Integer>> res) {
    boolean found = false;
    for (int i = 0; i < indeg.length; i++) {
        if (indeg[i] == 0) {
            found = true;
            indeg[i] = -1; // mark used
            for (int v : g[i]) indeg[v]--;
            path.add(i);
            allTopos(g, indeg, path, res);
            path.remove(path.size()-1);
            for (int v : g[i]) indeg[v]++;
            indeg[i] = 0;
        }
    }
    if (!found) res.add(new ArrayList<>(path));
}
```

## Complexity
Exponential in number of orders.

## Diagram
```mermaid
flowchart TD
  A[choose indeg 0] --> B[backtrack]
```
