---
notion_page_id: 3f5db6aa-17a8-818a-8ee6-e3b8c110e619
---
# 082 - Network Delay Time

## Summary
Given times for directed edges, find time for signal to reach all nodes.

## Core Idea
Run Dijkstra from source and take max distance.

## Java Skeleton
```java
int networkDelayTime(int[][] times, int n, int k) {
    List<int[]>[] g = new ArrayList[n+1];
    for (int i = 1; i <= n; i++) g[i] = new ArrayList<>();
    for (int[] t : times) g[t[0]].add(new int[]{t[1], t[2]});
    int[] dist = new int[n+1]; Arrays.fill(dist, Integer.MAX_VALUE);
    dist[k] = 0;
    PriorityQueue<int[]> pq = new PriorityQueue<>(Comparator.comparingInt(a -> a[0]));
    pq.add(new int[]{0, k});
    while (!pq.isEmpty()) {
        int[] cur = pq.poll();
        int d = cur[0], u = cur[1];
        if (d != dist[u]) continue;
        for (int[] e : g[u]) {
            int v = e[0], w = e[1];
            if (dist[v] > d + w) {
                dist[v] = d + w;
                pq.add(new int[]{dist[v], v});
            }
        }
    }
    int ans = 0;
    for (int i = 1; i <= n; i++) {
        if (dist[i] == Integer.MAX_VALUE) return -1;
        ans = Math.max(ans, dist[i]);
    }
    return ans;
}
```

## Complexity
Time: `O((V+E) log V)`
Space: `O(V+E)`

## Diagram
```mermaid
flowchart TD
  A[dijkstra] --> B[max dist]
```
