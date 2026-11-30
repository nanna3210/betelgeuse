---
notion_page_id: 3f5db6aa-17a8-817b-9706-de21e00f2b5e
---
# 043. Range sum query

## Summary
Answer range sum queries efficiently after preprocessing.

## Pattern
Prefix sum.

## Approach
Build prefix sums so any range sum is O(1).

## Step-by-Step
1. Build prefix array where prefix[i+1] = prefix[i] + nums[i].
2. For query [l,r], return prefix[r+1] - prefix[l].

## Example
Input: nums = [-2,0,3,-5,2,-1], query [2,5]
Output: -1

## Code Skeleton (Java)
```java
class NumArray {
    int[] prefix;
    NumArray(int[] nums) {
        prefix = new int[nums.length + 1];
        for (int i = 0; i < nums.length; i++) prefix[i + 1] = prefix[i] + nums[i];
    }
    int sumRange(int left, int right) {
        return prefix[right + 1] - prefix[left];
    }
}
```

## Complexity
- Time: O(n) preprocess, O(1) per query
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Build prefix sums] --> B[Query sum = prefix[r+1] - prefix[l]]
  B --> C[Return sum]
```
