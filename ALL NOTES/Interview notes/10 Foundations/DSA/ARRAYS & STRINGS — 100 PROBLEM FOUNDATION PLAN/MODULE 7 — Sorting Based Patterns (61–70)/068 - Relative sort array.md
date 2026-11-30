---
notion_page_id: 3f5db6aa-17a8-818a-b22c-d26f01efc72c
---
# 068. Relative sort array

## Summary
Sort arr1 so elements in arr2 appear first in the same order, then the rest ascending.

## Pattern
Counting / frequency + custom order.

## Approach
Count frequency of arr1; output arr2 order then remaining.

## Step-by-Step
1. Count occurrences of each value in arr1.
2. Output values from arr2 in order with their counts.
3. Output remaining values in ascending order.

## Example
Input: arr1 = [2,3,1,3,2,4,6,7,9,2,19], arr2 = [2,1,4,3,9,6]
Output: [2,2,2,1,4,3,3,9,6,7,19]

## Code Skeleton (Java)
```java
int[] relativeSortArray(int[] arr1, int[] arr2) {
    int max = 1000;
    int[] count = new int[max + 1];
    for (int x : arr1) count[x]++;
    int idx = 0;
    int[] res = new int[arr1.length];
    for (int x : arr2) while (count[x]-- > 0) res[idx++] = x;
    for (int x = 0; x <= max; x++) while (count[x]-- > 0) res[idx++] = x;
    return res;
}
```

## Complexity
- Time: O(n + max)
- Space: O(max)

## Diagram
```mermaid
flowchart LR
  A[Count arr1] --> B[Output arr2 order]
  B --> C[Output remaining sorted]
```
