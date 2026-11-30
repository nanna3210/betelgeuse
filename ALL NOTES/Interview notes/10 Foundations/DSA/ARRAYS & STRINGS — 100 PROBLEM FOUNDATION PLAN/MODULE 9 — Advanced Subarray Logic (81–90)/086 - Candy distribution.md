---
notion_page_id: 3f5db6aa-17a8-8117-a9a1-c02f1c9f9608
---
# 086. Candy distribution

## Summary
Distribute candies to children based on ratings with minimum candies.

## Pattern
Two-pass greedy.

## Approach
Assign candies increasing from left, then from right.

## Step-by-Step
1. Give each child 1 candy.
2. Left-to-right: if rating increases, candies[i] = candies[i-1] + 1.
3. Right-to-left: ensure right neighbor constraint.
4. Sum candies.

## Example
Input: [1,0,2]
Output: 5

## Code Skeleton (Java)
```java
int candy(int[] ratings) {
    int n = ratings.length;
    int[] candies = new int[n];
    Arrays.fill(candies, 1);
    for (int i = 1; i < n; i++) {
        if (ratings[i] > ratings[i-1]) candies[i] = candies[i-1] + 1;
    }
    for (int i = n - 2; i >= 0; i--) {
        if (ratings[i] > ratings[i+1]) candies[i] = Math.max(candies[i], candies[i+1] + 1);
    }
    int sum = 0;
    for (int c : candies) sum += c;
    return sum;
}
```

## Complexity
- Time: O(n)
- Space: O(n)

## Diagram
```mermaid
flowchart LR
  A[Init all = 1] --> B[Left pass]
  B --> C[Right pass]
  C --> D[Sum candies]
```
