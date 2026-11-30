---
notion_page_id: 3f5db6aa-17a8-81ef-97ee-d19196d024a7
---
# 035 - Word Ladder

## Summary
Find the shortest transformation sequence from begin to end by changing one letter at a time.

## Core Idea
BFS over words; precompute intermediate patterns with `*` to get neighbors.

## Java Skeleton
```java
int ladderLength(String begin, String end, List<String> wordList) {
    Set<String> dict = new HashSet<>(wordList);
    if (!dict.contains(end)) return 0;
    Map<String, List<String>> map = new HashMap<>();
    int L = begin.length();
    for (String w : dict) {
        for (int i = 0; i < L; i++) {
            String pat = w.substring(0,i) + '*' + w.substring(i+1);
            map.computeIfAbsent(pat, k -> new ArrayList<>()).add(w);
        }
    }
    Deque<String> q = new ArrayDeque<>();
    q.add(begin);
    Set<String> vis = new HashSet<>();
    vis.add(begin);
    int steps = 1;
    while (!q.isEmpty()) {
        int size = q.size();
        for (int s = 0; s < size; s++) {
            String cur = q.poll();
            if (cur.equals(end)) return steps;
            for (int i = 0; i < L; i++) {
                String pat = cur.substring(0,i) + '*' + cur.substring(i+1);
                for (String nei : map.getOrDefault(pat, List.of())) {
                    if (vis.add(nei)) q.add(nei);
                }
            }
        }
        steps++;
    }
    return 0;
}
```

## Complexity
Time: `O(N * L^2)`
Space: `O(N * L)`

## Diagram
```mermaid
flowchart TD
  A[word] --> B[pattern neighbors]
  B --> C[BFS levels]
```
