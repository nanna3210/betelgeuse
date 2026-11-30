---
notion_page_id: 3f5db6aa-17a8-81b7-9cd0-f0753e1ee2c9
---
# 063. Meeting rooms

## Summary
Determine if a person can attend all meetings without overlap.

## Pattern
Sort + overlap check.

## Approach
Sort by start time and verify no overlaps.

## Step-by-Step
1. Sort intervals by start.
2. If any interval starts before previous ends, return false.
3. Otherwise return true.

## Example
Input: [[0,30],[5,10],[15,20]]
Output: false

## Code Skeleton (Java)
```java
boolean canAttendMeetings(int[][] intervals) {
    Arrays.sort(intervals, (a,b) -> a[0] - b[0]);
    for (int i = 1; i < intervals.length; i++) {
        if (intervals[i][0] < intervals[i-1][1]) return false;
    }
    return true;
}
```

## Complexity
- Time: O(n log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Sort intervals] --> B[Check overlap]
  B --> C{Overlap?}
  C -->|Yes| D[Return false]
  C -->|No| E[Return true]
```
