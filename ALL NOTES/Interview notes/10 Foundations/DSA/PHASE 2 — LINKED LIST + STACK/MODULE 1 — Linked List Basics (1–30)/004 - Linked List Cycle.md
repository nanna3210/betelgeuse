---
notion_page_id: 3f5db6aa-17a8-818c-996d-fb3ab57a51de
---
# 004 - Linked List Cycle

## Summary
Determine if a linked list has a cycle.

## Pattern
Floyd’s Tortoise and Hare.

## Approach
Use two pointers moving at different speeds; if they meet, there is a cycle.

## Step-by-Step
1. Set `slow = head`, `fast = head`.
2. Move `slow` by 1, `fast` by 2.
3. If they meet, cycle exists.
4. If `fast` reaches null, no cycle.

## Example
Input: 1 → 2 → 3 → 4 → 2 (cycle back)
Output: true

## Code Skeleton (Java)
```java
boolean hasCycle(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
        if (slow == fast) return true;
    }
    return false;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[slow=head, fast=head] --> B[slow+1, fast+2]
  B --> C{slow == fast?}
  C -->|Yes| D[Cycle]
  C -->|No| E{fast null?}
  E -->|Yes| F[No cycle]
  E -->|No| B
```
