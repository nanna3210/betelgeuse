---
notion_page_id: 3f5db6aa-17a8-813f-9011-c0905a62fc20
---
# 035 - Rank of Permutation

## Summary
Find the lexicographic rank of a given permutation.

## Pattern
Factorial counting.

## Approach
Count how many smaller unused elements appear before each position.

## Step-by-Step
1. For each position, count smaller unused.
2. Add count * (n-i-1)!
3. Mark element as used.

## Example
Input: [3,1,2]
Output: 5 (1-indexed)

## Code Skeleton (Java)
```java
int permutationRank(int[] perm) {
    int n = perm.length;
    int[] fact = new int[n+1];
    fact[0] = 1;
    for (int i = 1; i <= n; i++) fact[i] = fact[i-1] * i;
    boolean[] used = new boolean[n+1];
    int rank = 1;
    for (int i = 0; i < n; i++) {
        int count = 0;
        for (int x = 1; x < perm[i]; x++) if (!used[x]) count++;
        rank += count * fact[n-i-1];
        used[perm[i]] = true;
    }
    return rank;
}
```

## Complexity
- Time: O(n^2)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[count smaller] --> B[add factorial block]
```
