---
notion_page_id: 3f5db6aa-17a8-81b4-aa59-eee6b119b164
---
# 039. Longest subarray with sum = k

## Summary
Find the longest subarray with sum equal to k.

## Pattern
Prefix sum + first index map.

## Approach
Store earliest index for each prefix sum to maximize length.

## Step-by-Step
1. Map prefix sum 0 to index -1.
2. Scan array, update sum.
3. If sum-k exists, update best length.
4. If sum not seen, store index.

## Example
Input: nums = [1, -1, 5, -2, 3], k = 3
Output: 4

## Code Skeleton (Java)
```java
int maxSubArrayLen(int[] nums, int k) {
    Map<Integer, Integer> first = new HashMap<>();
    first.put(0, -1);
    int sum = 0, best = 0;
    for (int i = 0; i < nums.length; i++) {
        sum += nums[i];
        if (first.containsKey(sum - k)) {
            best = Math.max(best, i - first.get(sum - k));
        }
        first.putIfAbsent(sum, i);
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
  A[sum=0, map{0:-1}] --> B[Scan nums]
  B --> C[sum += x]
  C --> D{sum-k seen?}
  D -->|Yes| E[Update best]
  D -->|No| F[Continue]
  E --> B
  F --> B
```
