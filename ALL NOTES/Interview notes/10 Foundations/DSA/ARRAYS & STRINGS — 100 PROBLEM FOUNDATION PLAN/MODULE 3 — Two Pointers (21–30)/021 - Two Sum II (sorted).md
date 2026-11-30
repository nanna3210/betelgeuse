---
notion_page_id: 3f5db6aa-17a8-8170-a847-c48c05cb6bbd
---
# 021. Two Sum II (sorted)

## Summary
Find two numbers in a sorted array that add up to target (1-indexed result).

## Pattern
Two pointers (sorted array).

## Approach
Start pointers at both ends and move inward based on sum.

## Step-by-Step
1. Set left = 0, right = n - 1.
2. If sum == target, return positions (left+1, right+1).
3. If sum < target, move left rightward; else move right leftward.

## Example
Input: numbers = [2,7,11,15], target = 9
Output: [1,2]

## Code Skeleton (Java)
```java
int[] twoSum(int[] numbers, int target) {
    int l = 0, r = numbers.length - 1;
    while (l < r) {
        int sum = numbers[l] + numbers[r];
        if (sum == target) return new int[] { l + 1, r + 1 };
        if (sum < target) l++;
        else r--;
    }
    return new int[0];
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[l=0,r=n-1] --> B[sum = numbers[l] + numbers[r]]
  B --> C{sum == target?}
  C -->|Yes| D[Return indices]
  C -->|No| E{sum < target?}
  E -->|Yes| F[l++]
  E -->|No| G[r--]
  F --> B
  G --> B
```
