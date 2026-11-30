---
notion_page_id: 3f5db6aa-17a8-81b0-81a2-eee5799aa766
---
# 058. Square root of x

## Summary
Compute the integer square root of a non-negative integer.

## Pattern
Binary search on answer.

## Approach
Search for the largest x such that x*x <= n.

## Step-by-Step
1. Set left = 0, right = n.
2. Compute mid.
3. If mid*mid <= n, move left up; else move right down.
4. Return best.

## Example
Input: n = 8
Output: 2

## Code Skeleton (Java)
```java
int mySqrt(int x) {
    long l = 0, r = x, ans = 0;
    while (l <= r) {
        long mid = l + (r - l) / 2;
        if (mid * mid <= x) {
            ans = mid;
            l = mid + 1;
        } else r = mid - 1;
    }
    return (int) ans;
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n] --> B[mid]
  B --> C{mid*mid <= n?}
  C -->|Yes| D[ans=mid; l=mid+1]
  C -->|No| E[r=mid-1]
  D --> B
  E --> B
```
