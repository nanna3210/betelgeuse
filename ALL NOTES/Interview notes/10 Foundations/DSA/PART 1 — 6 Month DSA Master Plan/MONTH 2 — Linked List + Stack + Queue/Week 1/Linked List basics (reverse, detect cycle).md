---
notion_page_id: 3f5db6aa-17a8-819e-8d39-f4174c86c686
---
# Linked List basics (reverse, detect cycle)

## Summary
Covers core singly linked list operations, reversing a list, and cycle detection.

## Key Ideas
- Node structure: value + next
- Use two pointers for cycle detection (slow/fast)
- Reverse iteratively by re-pointing next

## Reverse (Iterative)
```java
ListNode prev = null, cur = head;
while (cur != null) {
    ListNode next = cur.next;
    cur.next = prev;
    prev = cur;
    cur = next;
}
return prev;
```

## Detect Cycle (Floyd)
```java
ListNode slow = head, fast = head;
while (fast != null && fast.next != null) {
    slow = slow.next;
    fast = fast.next.next;
    if (slow == fast) return true;
}
return false;
```

## Practice
- Reverse Linked List
- Linked List Cycle
- Middle of Linked List
