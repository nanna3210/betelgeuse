---
notion_page_id: 3f5db6aa-17a8-81b6-b6d3-db0a6f493874
---
# 059. Koko eating bananas

## Summary
Find the minimum eating speed to finish piles within h hours.

## Pattern
Binary search on answer.

## Approach
Search speed k; compute hours needed for each k.

## Step-by-Step
1. Set left = 1, right = max(pile).
2. Compute hours for mid speed.
3. If hours <= h, move right; else move left.
4. Return left.

## Example
Input: piles = [3,6,7,11], h = 8
Output: 4

## Code Skeleton (Java)
```java
int minEatingSpeed(int[] piles, int h) {
    int l = 1, r = 0;
    for (int p : piles) r = Math.max(r, p);
    while (l < r) {
        int mid = l + (r - l) / 2;
        long hours = 0;
        for (int p : piles) hours += (p + mid - 1) / mid;
        if (hours <= h) r = mid;
        else l = mid + 1;
    }
    return l;
}
```

## Complexity
- Time: O(n log maxPile)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Search speed k] --> B[Compute hours]
  B --> C{hours <= h?}
  C -->|Yes| D[r=mid]
  C -->|No| E[l=mid+1]
  D --> A
  E --> A
```
