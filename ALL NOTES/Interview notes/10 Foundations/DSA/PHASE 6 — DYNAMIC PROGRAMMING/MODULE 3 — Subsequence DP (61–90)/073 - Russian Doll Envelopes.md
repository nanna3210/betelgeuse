---
notion_page_id: 3f5db6aa-17a8-81d7-801e-dba09115d887
---
# 073 - Russian Doll Envelopes

## Summary
Given envelopes `(w, h)`, find max number you can nest. Envelope A can fit in B if both width and height are smaller.

## Key Idea
Sort by width ascending and height descending, then find LIS on heights.

## Steps
1. Sort by `w asc`, and for equal `w`, sort `h desc`.
2. Run LIS on heights.

## Java Skeleton
```java
int maxEnvelopes(int[][] env) {
    java.util.Arrays.sort(env, (a,b) -> a[0]==b[0] ? b[1]-a[1] : a[0]-b[0]);
    int[] tails = new int[env.length];
    int size = 0;
    for (int[] e : env) {
        int h = e[1];
        int i = java.util.Arrays.binarySearch(tails, 0, size, h);
        if (i < 0) i = -(i + 1);
        tails[i] = h;
        if (i == size) size++;
    }
    return size;
}
```

## Complexity
Time: `O(n log n)`
Space: `O(n)`

## Diagram
```mermaid
flowchart TD
  A[sort by w asc, h desc] --> B[LIS on heights]
```
