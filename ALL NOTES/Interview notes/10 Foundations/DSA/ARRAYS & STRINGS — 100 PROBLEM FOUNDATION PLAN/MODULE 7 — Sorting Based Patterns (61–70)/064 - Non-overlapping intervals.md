---
notion_page_id: 3f5db6aa-17a8-8187-9a76-feefab28102d
---
# 064. Non-overlapping intervals

## Summary
Remove the minimum number of intervals to make the rest non-overlapping.

## Pattern
Sort by end time (greedy).

## Approach
Keep intervals with earliest end to maximize room for others.

## Step-by-Step
1. Sort intervals by end time.
2. Keep the first, track its end.
3. If next overlaps, increment removals.
4. Else update end.

## Example
Input: [[1,2],[2,3],[3,4],[1,3]]
Output: 1

## Code Skeleton (Java)
```java
int eraseOverlapIntervals(int[][] intervals) {
    Arrays.sort(intervals, (a,b) -> a[1]-b[1]);
    int end = intervals[0][1];
    int remove = 0;
    for (int i = 1; i < intervals.length; i++) {
        if (intervals[i][0] < end) remove++;
        else end = intervals[i][1];
    }
    return remove;
}
```

## Complexity
- Time: O(n log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Sort by end] --> B[Scan intervals]
  B --> C{Overlap?}
  C -->|Yes| D[Remove]
  C -->|No| E[Keep, update end]
  D --> B
  E --> B
```
