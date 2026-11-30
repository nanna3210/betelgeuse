---
notion_page_id: 3f5db6aa-17a8-814a-8eed-f03279da3c54
---
# 003 - Middle of Linked List

## Summary
Return the middle node of a linked list. If even length, return the second middle.

## Pattern
Slow/Fast pointers.

## Approach
Move `slow` by 1 and `fast` by 2. When `fast` reaches end, `slow` is at middle.

## Step-by-Step
1. Initialize `slow = head`, `fast = head`.
2. While `fast` and `fast.next` exist, move `slow` one step, `fast` two steps.
3. Return `slow`.

## Example
Input: 1 → 2 → 3 → 4 → 5
Output: node 3

## Code Skeleton (Java)
```java
ListNode middleNode(ListNode head) {
    ListNode slow = head, fast = head;
    while (fast != null && fast.next != null) {
        slow = slow.next;
        fast = fast.next.next;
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
  A[slow=head, fast=head] --> B[slow=slow.next]
  B --> C[fast=fast.next.next]
  C --> D{fast null or fast.next null?}
  D -->|No| B
  D -->|Yes| E[return slow]
```
