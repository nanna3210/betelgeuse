---
notion_page_id: 3f5db6aa-17a8-8137-b77e-fbd71e5329ad
---
# 087. Largest rectangle in histogram

## Summary
Find the largest rectangle area in a histogram.

## Pattern
Monotonic stack.

## Approach
Use stack of indices with increasing heights; compute area when popping.

## Step-by-Step
1. Use stack to maintain increasing bars.
2. For each bar, while smaller than top, pop and compute area.
3. After loop, clear stack.

## Example
Input: [2,1,5,6,2,3]
Output: 10

## Code Skeleton (Java)
```java
int largestRectangleArea(int[] heights) {
    Stack<Integer> stack = new Stack<>();
    int max = 0;
    for (int i = 0; i <= heights.length; i++) {
        int h = (i == heights.length) ? 0 : heights[i];
        while (!stack.isEmpty() && h < heights[stack.peek()]) {
            int height = heights[stack.pop()];
            int width = stack.isEmpty() ? i : i - stack.peek() - 1;
            max = Math.max(max, height * width);
        }
        stack.push(i);
    }
    return max;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Scan bars] --> B{current < stack top?}
  B -->|Yes| C[Pop and compute area]
  B -->|No| D[Push index]
  C --> B
  D --> A
```
