---
notion_page_id: 3f5db6aa-17a8-813f-8b3f-f747353cddc0
---
# 084 - Matchsticks to Square

## Summary
Decide if matchsticks can form a square.

## Pattern
Backtracking with bucket sums.

## Approach
Sort descending, place each stick into a side bucket.

## Step-by-Step
1. Total sum must be divisible by 4.
2. Try placing each stick into sides.
3. Prune if side exceeds target.

## Example
Input: [1,1,2,2,2]
Output: true

## Code Skeleton (Java)
```java
boolean makesquare(int[] nums) {
    // backtrack into 4 buckets
    return false;
}
```

## Complexity
- Time: Exponential
- Space: O(1)

## Diagram
```mermaid
flowchart TD
  A[stick] --> B[place in side]
```
