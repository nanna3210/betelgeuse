---
notion_page_id: 3f5db6aa-17a8-811d-a8ee-f48125781160
---
# 061. Merge intervals

## Summary
Merge overlapping intervals.

## Pattern
Sort + sweep.

## Approach
Sort intervals by start, then merge when overlapping.

## Step-by-Step
1. Sort intervals by start.
2. Initialize result with first interval.
3. If current overlaps, merge; else append.

## Example
Input: [[1,3],[2,6],[8,10],[15,18]]
Output: [[1,6],[8,10],[15,18]]

## Code Skeleton (Java)
```java
int[][] merge(int[][] intervals) {
    Arrays.sort(intervals, (a,b) -> a[0] - b[0]);
    List<int[]> res = new ArrayList<>();
    int[] cur = intervals[0];
    for (int i = 1; i < intervals.length; i++) {
        if (intervals[i][0] <= cur[1]) cur[1] = Math.max(cur[1], intervals[i][1]);
        else { res.add(cur); cur = intervals[i]; }
    }
    res.add(cur);
    return res.toArray(new int[res.size()][]);
}
```

## Complexity
- Time: O(n log n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Sort intervals] --> B[Scan and merge]
  B --> C[Output merged list]
```
