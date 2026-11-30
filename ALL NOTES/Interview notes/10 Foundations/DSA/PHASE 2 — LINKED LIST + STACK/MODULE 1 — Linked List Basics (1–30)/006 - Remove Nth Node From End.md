---
notion_page_id: 3f5db6aa-17a8-814f-be84-f6b716c9b5ef
---
# 006 - Remove Nth Node From End

## Summary
Remove the nth node from the end of a list in one pass.

## Pattern
Two pointers with gap.

## Approach
Move fast pointer n steps ahead, then move both until fast reaches end.

## Step-by-Step
1. Use dummy node pointing to head.
2. Move fast n steps.
3. Move fast and slow together until fast.next is null.
4. Remove slow.next.

## Example
Input: 1 → 2 → 3 → 4 → 5, n=2
Output: 1 → 2 → 3 → 5

## Code Skeleton (Java)
```java
ListNode removeNthFromEnd(ListNode head, int n) {
    ListNode dummy = new ListNode(0);
    dummy.next = head;
    ListNode fast = dummy, slow = dummy;
    for (int i = 0; i < n; i++) fast = fast.next;
    while (fast.next != null) {
        fast = fast.next;
        slow = slow.next;
    }
    slow.next = slow.next.next;
    return dummy.next;
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[fast ahead by n] --> B[move fast+slow]
  B --> C{fast at end?}
  C -->|No| B
  C -->|Yes| D[remove slow.next]
```
