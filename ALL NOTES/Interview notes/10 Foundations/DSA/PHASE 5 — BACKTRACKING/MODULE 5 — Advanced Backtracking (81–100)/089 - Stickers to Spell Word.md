---
notion_page_id: 3f5db6aa-17a8-8113-a3fc-f2568798fcf1
---
# 089 - Stickers to Spell Word

## Summary
Minimum stickers needed to form a target word.

## Pattern
Backtracking + memo.

## Approach
Try each sticker, reduce target, memoize best.

## Step-by-Step
1. If target empty, return 0.
2. For each sticker, apply and recurse.
3. Take min.

## Example
Input: stickers=["with","example"], target="thehat"
Output: 3

## Code Skeleton (Java)
```java
int minStickers(String[] stickers, String target) {
    // DFS with memo
    return 0;
}
```

## Complexity
- Time: Exponential
- Space: O(2^n)

## Diagram
```mermaid
flowchart TD
  A[target] --> B[use sticker]
```
