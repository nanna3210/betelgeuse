---
notion_page_id: 3f5db6aa-17a8-8180-bfc4-c2410990bc0d
---
# 117 - Remove Stones

## Summary
Remove max stones where stones share row or column.

## Core Idea
Union stones by row/col. Answer = stones - components.

## Java Skeleton
```java
int removeStones(int[][] stones) {
    DSU dsu = new DSU(20000);
    Set<Integer> seen = new HashSet<>();
    for (int[] s : stones) {
        int r = s[0], c = s[1] + 10000;
        dsu.union(r, c);
        seen.add(r); seen.add(c);
    }
    int comps = 0;
    for (int x : seen) if (dsu.find(x) == x) comps++;
    return stones.length - comps;
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[union row+col] --> B[stones - components]
```
