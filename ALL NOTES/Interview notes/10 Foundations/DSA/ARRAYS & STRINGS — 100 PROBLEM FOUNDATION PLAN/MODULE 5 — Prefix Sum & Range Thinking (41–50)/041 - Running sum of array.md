---
notion_page_id: 3f5db6aa-17a8-8141-bb0c-db0966dedb56
---
# 041. Running sum of array

## Summary
Compute prefix sums for all positions.

## Pattern
Prefix sum.

## Approach
Iterate and accumulate running sum.

## Step-by-Step
1. Set running sum = 0.
2. For each element, running sum += element.
3. Store running sum in output.

## Example
Input: [1,2,3,4]
Output: [1,3,6,10]

## Code Skeleton (Java)
```java
int[] runningSum(int[] nums) {
    int[] res = new int[nums.length];
    int sum = 0;
    for (int i = 0; i < nums.length; i++) {
        sum += nums[i];
        res[i] = sum;
    }
    return res;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[sum=0] --> B[sum += nums[i]]
  B --> C[res[i] = sum]
  C --> D{more?}
  D -->|Yes| B
  D -->|No| E[Return res]
```
