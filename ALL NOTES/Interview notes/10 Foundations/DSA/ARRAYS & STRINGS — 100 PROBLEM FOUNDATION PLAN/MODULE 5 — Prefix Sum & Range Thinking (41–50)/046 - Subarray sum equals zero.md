---
notion_page_id: 3f5db6aa-17a8-8162-a4ba-c64a194d0e2c
---
# 046. Subarray sum equals zero

## Summary
Check if any subarray has sum 0.

## Pattern
Prefix sum + hash set.

## Approach
If the same prefix sum appears twice, the subarray between them sums to 0.

## Step-by-Step
1. Use a set for seen prefix sums.
2. Add 0 initially.
3. Track running sum; if seen, return true.

## Example
Input: [4,2,-3,1,6]
Output: true

## Code Skeleton (Java)
```java
boolean hasZeroSumSubarray(int[] nums) {
    Set<Integer> seen = new HashSet<>();
    seen.add(0);
    int sum = 0;
    for (int x : nums) {
        sum += x;
        if (seen.contains(sum)) return true;
        seen.add(sum);
    }
    return false;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[sum=0, set{0}] --> B[sum += x]
  B --> C{sum in set?}
  C -->|Yes| D[Return true]
  C -->|No| E[Add sum]
  E --> B
```
