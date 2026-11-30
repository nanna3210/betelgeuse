---
notion_page_id: 3f5db6aa-17a8-81eb-9f91-ff02f565c2c7
---
# 057 - Minimum Cost to Cut Board (Grid DP)

## Summary
You have a board and need to cut it into pieces; each cut costs the current piece length/width. Minimize total cost.

## Key Idea
This is interval DP on 2D cuts. Similar to Matrix Chain / Burst Balloons but 2D.

## State
`dp[x1][x2][y1][y2]` = min cost to cut sub-rectangle.

## Transition
Try all possible horizontal and vertical cuts:
`dp = min( cost + dp(top) + dp(bottom) )`.

## Note
This is heavy; usually solved with memoization.

## Java Skeleton
```java
int minCutCost(int m, int n, int[] hCuts, int[] vCuts) {
    java.util.Arrays.sort(hCuts);
    java.util.Arrays.sort(vCuts);
    return solve(0, m, 0, n, hCuts, vCuts, new java.util.HashMap<>());
}

int solve(int x1, int x2, int y1, int y2, int[] h, int[] v, java.util.Map<String,Integer> memo) {
    String key = x1+","+x2+","+y1+","+y2;
    if (memo.containsKey(key)) return memo.get(key);
    int best = 0;
    int cost = (x2 - x1) + (y2 - y1);
    int ans = Integer.MAX_VALUE;

    boolean cut = false;
    for (int cutRow : h) {
        if (cutRow > x1 && cutRow < x2) {
            cut = true;
            ans = Math.min(ans, cost + solve(x1, cutRow, y1, y2, h, v, memo) + solve(cutRow, x2, y1, y2, h, v, memo));
        }
    }
    for (int cutCol : v) {
        if (cutCol > y1 && cutCol < y2) {
            cut = true;
            ans = Math.min(ans, cost + solve(x1, x2, y1, cutCol, h, v, memo) + solve(x1, x2, cutCol, y2, h, v, memo));
        }
    }
    if (!cut) ans = 0;
    memo.put(key, ans);
    return ans;
}
```

## Complexity
Exponential without memo; with memo depends on number of sub-rectangles.

## Diagram
```mermaid
flowchart TD
  A[sub-rect] --> B[try horizontal cuts]
  A --> C[try vertical cuts]
  B --> D[min cost]
  C --> D
```
