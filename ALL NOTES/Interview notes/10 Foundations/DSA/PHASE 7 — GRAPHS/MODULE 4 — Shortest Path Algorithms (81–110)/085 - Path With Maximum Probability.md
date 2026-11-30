---
notion_page_id: 3f5db6aa-17a8-8120-b1f8-e4fde7ff1469
---
# 085 - Path With Maximum Probability

## Summary
Maximize probability path between two nodes.

## Core Idea
Dijkstra variant with max-heap and multiplicative probabilities.

## Java Skeleton
```java
double maxProbability(int n, int[][] edges, double[] succProb, int start, int end) {
    List<int[]>[] g = new ArrayList[n];
    for (int i = 0; i < n; i++) g[i] = new ArrayList<>();
    for (int i = 0; i < edges.length; i++) {
        int u=edges[i][0], v=edges[i][1];
        g[u].add(new int[]{v,i}); g[v].add(new int[]{u,i});
    }
    double[] prob = new double[n]; prob[start]=1.0;
    PriorityQueue<int[]> pq = new PriorityQueue<>((a,b)->Double.compare(prob[b[0]], prob[a[0]]));
    pq.add(new int[]{start});
    while (!pq.isEmpty()) {
        int u = pq.poll()[0];
        if (u == end) return prob[u];
        for (int[] e : g[u]) {
            int v = e[0]; double p = succProb[e[1]];
            if (prob[v] < prob[u] * p) {
                prob[v] = prob[u] * p;
                pq.add(new int[]{v});
            }
        }
    }
    return 0.0;
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[max-heap] --> B[relax prob]
```
