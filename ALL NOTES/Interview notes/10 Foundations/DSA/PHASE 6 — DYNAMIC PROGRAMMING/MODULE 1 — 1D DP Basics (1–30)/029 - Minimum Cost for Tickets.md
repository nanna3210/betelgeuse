---
notion_page_id: 3f5db6aa-17a8-8164-aab1-d16e7b6c4712
---
# 029 - Minimum Cost for Tickets

## Summary
Find min cost to cover travel days with passes.

## Pattern
1D DP over days.

## Approach
dp[day] = min cost to cover up to day.

## Step-by-Step
1. For each day, compute min of 1/7/30 day pass.
2. Return dp[lastDay].

## Example
Input: days=[1,4,6,7,8,20], costs=[2,7,15]
Output: 11

## Code Skeleton (Java)
```java
int mincostTickets(int[] days, int[] costs) {
    // dp over days
    return 0;
}
```

## Complexity
- Time: O(maxDay)
- Space: O(maxDay)

## Diagram
```mermaid
flowchart LR
  A[dp[day]] --> B[min pass]
```
