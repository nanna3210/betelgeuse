---
notion_page_id: 3f5db6aa-17a8-8130-93d4-f4a602b91bba
---
# 090. Longest consecutive sequence

## Summary
Find the length of the longest consecutive sequence in an unsorted array.

## Pattern
Hash set.

## Approach
Start sequences only at numbers where num-1 is absent.

## Step-by-Step
1. Put all numbers into a set.
2. For each number, if num-1 not in set, start counting upward.
3. Track maximum length.

## Example
Input: [100,4,200,1,3,2]
Output: 4 (sequence 1,2,3,4)

## Code Skeleton (Java)
```java
int longestConsecutive(int[] nums) {
    Set<Integer> set = new HashSet<>();
    for (int x : nums) set.add(x);
    int best = 0;
    for (int x : nums) {
        if (!set.contains(x - 1)) {
            int cur = x;
            int len = 1;
            while (set.contains(cur + 1)) { cur++; len++; }
            best = Math.max(best, len);
        }
    }
    return best;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Build set] --> B[For each num]
  B --> C{num-1 in set?}
  C -->|Yes| D[Skip]
  C -->|No| E[Count forward]
  E --> F[Update best]
  F --> B
```
