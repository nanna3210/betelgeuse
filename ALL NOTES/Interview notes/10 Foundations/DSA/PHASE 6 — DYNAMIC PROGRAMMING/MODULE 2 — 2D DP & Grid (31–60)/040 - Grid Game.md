# 040 - Grid Game

## Summary
Two-row grid. Robot1 moves from left to right, can switch rows once. Robot2 then collects the remaining cells. Robot1 wants to minimize Robot2's maximum possible score.

## Key Idea
If Robot1 switches at column `i`, then Robot2 can take:
- top remaining sum to the right of `i`
- bottom remaining sum to the left of `i`
Robot2 chooses the larger of those. Robot1 chooses `i` to minimize that maximum.

## Steps
1. Compute prefix sums for both rows.
2. For each column `i` as switch point:
   - `topRemaining = totalTop - prefixTop[i]`
   - `bottomRemaining = prefixBottom[i-1]` (0 if i=0)
   - Robot2 score = `max(topRemaining, bottomRemaining)`
3. Take min over all `i`.

## Example
Grid:
```
2 5 4
1 5 1
```
Prefix top = [2,7,11]
Prefix bottom = [1,6,7]
Switch at i=1:
 topRemaining = 11 - 7 = 4
 bottomRemaining = 1
 Robot2 = max(4,1) = 4
Answer = 4.

## Java Skeleton
```java
long gridGame(int[][] grid) {
    int n = grid[0].length;
    long[] top = new long[n];
    long[] bottom = new long[n];
    top[0] = grid[0][0];
    bottom[0] = grid[1][0];
    for (int i = 1; i < n; i++) {
        top[i] = top[i-1] + grid[0][i];
        bottom[i] = bottom[i-1] + grid[1][i];
    }
    long totalTop = top[n-1];
    long ans = Long.MAX_VALUE;
    for (int i = 0; i < n; i++) {
        long topRemaining = totalTop - top[i];
        long bottomRemaining = (i == 0) ? 0 : bottom[i-1];
        long robot2 = Math.max(topRemaining, bottomRemaining);
        ans = Math.min(ans, robot2);
    }
    return ans;
}
```

## Complexity
Time: `O(n)`
Space: `O(n)` (can be `O(1)` by running sums).

## Diagram
```mermaid
flowchart LR
  A[Switch at i] --> B[topRemaining]
  A --> C[bottomRemaining]
  B --> D[max]
  C --> D
  D --> E[min over i]
```
