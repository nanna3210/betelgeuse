---
notion_page_id: 3f5db6aa-17a8-8171-87e3-de9f9974366e
---
# 065. Minimum platforms

## Summary
Find minimum platforms needed so no train waits.

## Pattern
Sort + two pointers.

## Approach
Sort arrivals and departures, then count overlaps.

## Step-by-Step
1. Sort arrival and departure arrays.
2. If next arrival <= current departure, need a platform.
3. Else free a platform by moving departure pointer.
4. Track max platforms needed.

## Example
Input: arr = [900, 940, 950, 1100, 1500, 1800]
       dep = [910, 1200, 1120, 1130, 1900, 2000]
Output: 3

## Code Skeleton (Java)
```java
int findPlatform(int[] arr, int[] dep) {
    Arrays.sort(arr);
    Arrays.sort(dep);
    int i = 0, j = 0, plat = 0, maxPlat = 0;
    while (i < arr.length) {
        if (arr[i] <= dep[j]) { plat++; i++; }
        else { plat--; j++; }
        maxPlat = Math.max(maxPlat, plat);
    }
    return maxPlat;
}
```

## Complexity
- Time: O(n log n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Sort arrivals/dep] --> B[Two pointers scan]
  B --> C[Update platform count]
  C --> D[Return max platforms]
```
