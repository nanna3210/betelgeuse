---
notion_page_id: 3f5db6aa-17a8-810b-a5ac-d774d73cdfa2
---
# 118 - Smallest Equivalent String

## Summary
Given equivalences between letters, map each char to smallest in its set.

## Core Idea
Union-Find on 26 letters; always attach larger to smaller.

## Java Skeleton
```java
String smallestEquivalentString(String s1, String s2, String base) {
    DSU dsu = new DSU(26);
    for (int i = 0; i < s1.length(); i++) {
        dsu.union(s1.charAt(i)-'a', s2.charAt(i)-'a');
    }
    StringBuilder sb = new StringBuilder();
    for (char ch : base.toCharArray()) {
        sb.append((char)('a' + dsu.find(ch-'a')));
    }
    return sb.toString();
}
```

## Complexity
Time: `O(n α(n))`
Space: `O(1)`

## Diagram
```mermaid
flowchart TD
  A[union letters] --> B[map to smallest]
```
