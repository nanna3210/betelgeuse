---
notion_page_id: 3f5db6aa-17a8-8180-a1bb-da20e27519a9
---
# 113 - Accounts Merge

## Summary
Merge accounts that share emails.

## Core Idea
Union-Find on email indices. Group by root.

## Java Skeleton
```java
// Map email -> id. Union all emails in same account.
```

## Complexity
Time: `O(N α(N))`
Space: `O(N)`

## Diagram
```mermaid
flowchart TD
  A[emails] --> B[union]
```
