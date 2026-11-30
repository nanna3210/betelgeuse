---
notion_page_id: 3f5db6aa-17a8-8126-8d5b-dd7c95a5aa96
---
# 038. Fruit into baskets

## Summary
Maximize number of fruits with at most two types.

## Pattern
Sliding window (at most 2 distinct).

## Approach
Use frequency map and shrink if more than 2 types.

## Step-by-Step
1. Expand right and add fruit type.
2. While types > 2, shrink left.
3. Track best window length.

## Example
Input: [1,2,1]
Output: 3

## Code Skeleton (Java)
```java
int totalFruit(int[] fruits) {
    Map<Integer, Integer> freq = new HashMap<>();
    int left = 0, best = 0;
    for (int right = 0; right < fruits.length; right++) {
        freq.put(fruits[right], freq.getOrDefault(fruits[right], 0) + 1);
        while (freq.size() > 2) {
            int f = fruits[left++];
            freq.put(f, freq.get(f) - 1);
            if (freq.get(f) == 0) freq.remove(f);
        }
        best = Math.max(best, right - left + 1);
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
  A[Expand right] --> B[Add fruit]
  B --> C{types > 2?}
  C -->|Yes| D[Shrink left]
  C -->|No| E[Update best]
  D --> C
  E --> A
```
