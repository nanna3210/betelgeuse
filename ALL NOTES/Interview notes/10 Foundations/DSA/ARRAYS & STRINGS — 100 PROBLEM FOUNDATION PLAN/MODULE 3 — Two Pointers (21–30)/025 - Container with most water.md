---
notion_page_id: 3f5db6aa-17a8-81fc-abd0-f04d2f1869e5
---
# 025. Container with most water

## Summary
Find two lines that form the container with the most water.

## Pattern
Two pointers with greedy shrink.

## Approach
Start at both ends, compute area, move the smaller height inward.

## Step-by-Step
1. Set left = 0, right = n-1.
2. Compute area = min(h[left], h[right]) * (right-left).
3. Move pointer at smaller height.
4. Track max area.

## Example
Input: [1,8,6,2,5,4,8,3,7]
Output: 49

## Code Skeleton (Java)
```java
int maxArea(int[] height) {
    int l = 0, r = height.length - 1;
    int best = 0;
    while (l < r) {
        int area = Math.min(height[l], height[r]) * (r - l);
        best = Math.max(best, area);
        if (height[l] < height[r]) l++;
        else r--;
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[Compute area]
  B --> C{height[l] < height[r]?}
  C -->|Yes| D[l++]
  C -->|No| E[r--]
  D --> B
  E --> B
```
