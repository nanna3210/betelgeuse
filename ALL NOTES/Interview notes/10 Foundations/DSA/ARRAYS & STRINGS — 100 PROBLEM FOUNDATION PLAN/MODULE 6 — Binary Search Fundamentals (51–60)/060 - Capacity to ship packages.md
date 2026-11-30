---
notion_page_id: 3f5db6aa-17a8-8155-a86c-f683730fbb66
---
# 060. Capacity to ship packages

## Summary
Find the minimum ship capacity to ship packages within D days.

## Pattern
Binary search on answer.

## Approach
Search capacity; simulate days needed.

## Step-by-Step
1. left = max(weights), right = sum(weights).
2. For mid capacity, simulate shipping days.
3. If days <= D, shrink right; else increase left.
4. Return left.

## Example
Input: weights = [1,2,3,4,5,6,7,8,9,10], D = 5
Output: 15

## Code Skeleton (Java)
```java
int shipWithinDays(int[] weights, int D) {
    int l = 0, r = 0;
    for (int w : weights) { l = Math.max(l, w); r += w; }
    while (l < r) {
        int mid = l + (r - l) / 2;
        int days = 1, cur = 0;
        for (int w : weights) {
            if (cur + w > mid) { days++; cur = 0; }
            cur += w;
        }
        if (days <= D) r = mid;
        else l = mid + 1;
    }
    return l;
}
```

## Complexity
- Time: O(n log sumWeights)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Search capacity] --> B[Simulate days]
  B --> C{days <= D?}
  C -->|Yes| D[r=mid]
  C -->|No| E[l=mid+1]
  D --> A
  E --> A
```
