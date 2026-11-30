---
notion_page_id: 3f5db6aa-17a8-810b-a7aa-cf81ba9349da
---
# 062. Insert interval

## Summary
Insert a new interval and merge overlaps.

## Pattern
Linear sweep with merge.

## Approach
Add intervals before, merge overlaps with new, then add the rest.

## Step-by-Step
1. Add all intervals ending before new starts.
2. Merge all overlapping intervals with new.
3. Add remaining intervals.

## Example
Input: intervals = [[1,3],[6,9]], new = [2,5]
Output: [[1,5],[6,9]]

## Code Skeleton (Java)
```java
int[][] insert(int[][] intervals, int[] newInterval) {
    List<int[]> res = new ArrayList<>();
    int i = 0;
    while (i < intervals.length && intervals[i][1] < newInterval[0]) res.add(intervals[i++]);
    while (i < intervals.length && intervals[i][0] <= newInterval[1]) {
        newInterval[0] = Math.min(newInterval[0], intervals[i][0]);
        newInterval[1] = Math.max(newInterval[1], intervals[i][1]);
        i++;
    }
    res.add(newInterval);
    while (i < intervals.length) res.add(intervals[i++]);
    return res.toArray(new int[res.size()][]);
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Add intervals before] --> B[Merge overlaps with new]
  B --> C[Add remaining intervals]
  C --> D[Return]
```
