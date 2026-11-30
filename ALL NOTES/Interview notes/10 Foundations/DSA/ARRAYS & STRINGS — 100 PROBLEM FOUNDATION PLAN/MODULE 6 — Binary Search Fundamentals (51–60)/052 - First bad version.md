---
notion_page_id: 3f5db6aa-17a8-813a-aac8-cc26d7e5186f
---
# 052. First bad version

## Summary
Find the first bad version using a given API.

## Pattern
Binary search on answer.

## Approach
Search for the leftmost bad version.

## Step-by-Step
1. Set left = 1, right = n.
2. If mid is bad, move right to mid.
3. If mid is good, move left to mid + 1.
4. Return left.

## Example
Input: n = 5, firstBad = 4
Output: 4

## Code Skeleton (Java)
```java
int firstBadVersion(int n) {
    int l = 1, r = n;
    while (l < r) {
        int mid = l + (r - l) / 2;
        if (isBadVersion(mid)) r = mid;
        else l = mid + 1;
    }
    return l;
}
```

## Complexity
- Time: O(log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=1,r=n] --> B[mid]
  B --> C{bad?}
  C -->|Yes| D[r=mid]
  C -->|No| E[l=mid+1]
  D --> B
  E --> B
```
