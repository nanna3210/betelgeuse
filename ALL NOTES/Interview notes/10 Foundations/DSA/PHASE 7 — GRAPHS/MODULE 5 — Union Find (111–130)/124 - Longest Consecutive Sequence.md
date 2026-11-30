---
notion_page_id: 3f5db6aa-17a8-8127-b721-e6a2ece8e7c6
---
# 124 - Longest Consecutive Sequence

## Summary
Find longest consecutive sequence in array.

## Core Idea
Union-Find on numbers (map value -> id).

## Java Skeleton
```java
int longestConsecutive(int[] nums) {
    Map<Integer, Integer> id = new HashMap<>();
    DSU dsu = new DSU(nums.length * 2 + 1);
    int idx = 0;
    for (int x : nums) {
        if (id.containsKey(x)) continue;
        id.put(x, idx);
        if (id.containsKey(x-1)) dsu.union(idx, id.get(x-1));
        if (id.containsKey(x+1)) dsu.union(idx, id.get(x+1));
        idx++;
    }
    return dsu.maxSize();
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[x] --> B[union x-1,x+1]
```
