---
notion_page_id: 3f5db6aa-17a8-81cf-9947-edc7464e5f64
---
# 100. Longest increasing subsequence

## Summary
Find the length of the longest increasing subsequence.

## Pattern
DP + binary search (patience sorting).

## Approach
Maintain a tails array where tails[i] is the smallest tail of an increasing subsequence of length i+1.

## Step-by-Step
1. Initialize empty list tails.
2. For each number, find its position via binary search.
3. Replace or append.
4. Length of tails is answer.

## Example
Input: [10,9,2,5,3,7,101,18]
Output: 4

## Code Skeleton (Java)
```java
int lengthOfLIS(int[] nums) {
    int[] tails = new int[nums.length];
    int size = 0;
    for (int x : nums) {
        int l = 0, r = size;
        while (l < r) {
            int mid = (l + r) / 2;
            if (tails[mid] < x) l = mid + 1;
            else r = mid;
        }
        tails[l] = x;
        if (l == size) size++;
    }
    return size;
}
```

## Complexity
- Time: O(n log n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Iterate nums] --> B[Binary search in tails]
  B --> C[Replace or append]
  C --> D[Answer = tails length]
```
