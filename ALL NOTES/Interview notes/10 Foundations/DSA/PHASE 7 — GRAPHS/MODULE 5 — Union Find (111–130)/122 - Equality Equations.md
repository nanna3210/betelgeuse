---
notion_page_id: 3f5db6aa-17a8-81bf-8c38-c7fa949cd2ce
---
# 122 - Satisfiability of Equality Equations

## Summary
Given equations like a==b / a!=b, determine if they can be satisfied.

## Core Idea
Union all equalities, then verify inequalities.

## Java Skeleton
```java
boolean equationsPossible(String[] equations) {
    DSU dsu = new DSU(26);
    for (String e : equations) if (e.charAt(1) == '=') dsu.union(e.charAt(0)-'a', e.charAt(3)-'a');
    for (String e : equations) if (e.charAt(1) == '!') {
        if (dsu.find(e.charAt(0)-'a') == dsu.find(e.charAt(3)-'a')) return false;
    }
    return true;
}
```

## Complexity
Time: `O(n α(26))`
Space: `O(1)`

## Diagram
```mermaid
flowchart TD
  A[union equalities] --> B[check inequalities]
```
