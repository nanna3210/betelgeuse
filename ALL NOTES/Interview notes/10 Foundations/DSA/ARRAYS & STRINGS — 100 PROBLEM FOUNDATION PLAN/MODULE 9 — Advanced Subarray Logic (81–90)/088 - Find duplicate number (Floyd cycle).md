---
notion_page_id: 3f5db6aa-17a8-81b8-a8bb-c00998567717
---
# 088. Find duplicate number (Floyd cycle)

## Summary
Find the duplicate number in an array using cycle detection.

## Pattern
Floyd's Tortoise and Hare.

## Approach
Treat array values as pointers to indices.

## Step-by-Step
1. Move slow by 1 step, fast by 2 steps until they meet.
2. Reset slow to start; move both by 1.
3. Meeting point is the duplicate.

## Example
Input: [1,3,4,2,2]
Output: 2

## Code Skeleton (Java)
```java
int findDuplicate(int[] nums) {
    int slow = nums[0], fast = nums[0];
    do {
        slow = nums[slow];
        fast = nums[nums[fast]];
    } while (slow != fast);
    slow = nums[0];
    while (slow != fast) {
        slow = nums[slow];
        fast = nums[fast];
    }
    return slow;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Start slow/fast] --> B[Move slow 1, fast 2]
  B --> C{Meet?}
  C -->|No| B
  C -->|Yes| D[Reset slow]
  D --> E[Move both 1]
  E --> F[Meet at duplicate]
```
