---
notion_page_id: 3f5db6aa-17a8-81d6-9a98-e82ecbe2b12a
---
# 018. Find all duplicates in array

## Summary
Find all values that appear twice when numbers are in range 1..n.

## Pattern
Index marking (sign flip).

## Approach
Use the value as an index; if already negative, it's a duplicate.

## Step-by-Step
1. For each number x, use idx = abs(x) - 1.
2. If nums[idx] is negative, x is a duplicate.
3. Otherwise, negate nums[idx] to mark seen.
4. Collect duplicates in a list.

## Example
Input: [4,3,2,7,8,2,3,1]
Output: [2, 3]

## Code Skeleton (Java)
```java
List<Integer> findDuplicates(int[] nums) {
    List<Integer> res = new ArrayList<>();
    for (int i = 0; i < nums.length; i++) {
        int idx = Math.abs(nums[i]) - 1;
        if (nums[idx] < 0) res.add(Math.abs(nums[i]));
        else nums[idx] = -nums[idx];
    }
    return res;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Take value x] --> B[idx = abs(x)-1]
  B --> C{nums[idx] < 0?}
  C -->|Yes| D[Duplicate found]
  C -->|No| E[Mark nums[idx] negative]
  D --> F[Continue]
  E --> F
  F --> A
```
