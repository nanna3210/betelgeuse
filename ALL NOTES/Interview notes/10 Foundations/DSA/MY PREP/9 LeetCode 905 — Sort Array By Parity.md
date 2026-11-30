---
notion_page_id: 3f5db6aa-17a8-8137-92b5-f7270d6b32b3
---
# LeetCode 905 — Sort Array By Parity (Your Version)

Your solution is **correct and follows the same template**. Let me verify with a full dry run and explain why it works.

---

## Your Code

```java
int[] numbers = { 3, 1, 2, 4 };
int left = 0;

for (int right = 0; right < numbers.length; right++) {
    if (numbers[right] % 2 == 0) {
        int temp = numbers[left];
        numbers[left] = numbers[right];
        numbers[right] = temp;
        left++;
    }
}
System.out.println(Arrays.toString(numbers));
```

### Mapping to the Template

| Template Piece | Your Code |
| :--- | :--- |
| `count` / `j` (slow pointer) | `left` |
| `i` (fast pointer) | `right` |
| Condition | `numbers[right] % 2 == 0` |
| Action | **swap** (not overwrite) |
| Return | (prints array; problem allows any valid arrangement) |

✅ **Identical template**, just renamed variables (`left`/`right` instead of `j`/`i`).

---

## Why Swap (Not Overwrite)?

This is the key difference from LC 26 and LC 27:

- **LC 26/27** → overwrite is fine because discarded values don't matter (trailing garbage is ignored).
- **LC 905** → every element must be **preserved**. Evens go left, odds go right. Nothing is thrown away.

So we **swap** the even number at `right` with whatever is at `left`, pushing the odd element to `right`.

---

## Dry Run: `numbers = [3, 1, 2, 4]`

### Initial State — `left = 0`, `right = 0`

```
Index :   0    1    2    3
Value :   3    1    2    4
          left
          right
```

---

### Iteration 1 — `right = 0`

- `numbers[0] = 3` → `3 % 2 == 0`? **No** → skip
- `left` unchanged

```
Index :   0    1    2    3
Value :   3    1    2    4
          left
          right
```

---

### Iteration 2 — `right = 1`

- `numbers[1] = 1` → `1 % 2 == 0`? **No** → skip

```
Index :   0    1    2    3
Value :   3    1    2    4
          left
               right
```

---

### Iteration 3 — `right = 2`

- `numbers[2] = 2` → `2 % 2 == 0`? **Yes**
- Swap `numbers[left]` and `numbers[right]` → swap `numbers[0]` and `numbers[2]`
- `numbers = [2, 1, 3, 4]`, then `left++` → `left = 1`

```
Index :   0    1    2    3
Value :   2    1    3    4
               left
                    right
```

---

### Iteration 4 — `right = 3`

- `numbers[3] = 4` → `4 % 2 == 0`? **Yes**
- Swap `numbers[left]` and `numbers[right]` → swap `numbers[1]` and `numbers[3]`
- `numbers = [2, 4, 3, 1]`, then `left++` → `left = 2`

```
Index :   0    1    2    3
Value :   2    4    3    1
                    left
                    right
```

Loop ends (`right = 4` is not `< 4`).

---

### Final State

```
Index :   0    1    2    3
Value :   2    4    3    1
                    left
         └─ evens ─┘  └─ odds ─┘
```

**Output:** `[2, 4, 3, 1]`

✅ All evens on the left, all odds on the right. This is a **valid** answer (LeetCode accepts any order within each group).

---

## Quick Reference Table

| Step | `right` | `numbers[right]` | Even? | Swap indices | `left` after | Array |
|------|---------|------------------|-------|--------------|--------------|-------|
| 0 | 0 | 3 | No | — | 0 | `[3, 1, 2, 4]` |
| 1 | 1 | 1 | No | — | 0 | `[3, 1, 2, 4]` |
| 2 | 2 | 2 | Yes | swap 0↔2 | 1 | `[2, 1, 3, 4]` |
| 3 | 3 | 4 | Yes | swap 1↔3 | 2 | `[2, 4, 3, 1]` |

---

## Comparison: Swap vs Overwrite (Same Template)

| Problem | Condition | Action | Why |
| :--- | :--- | :--- | :--- |
| LC 26 Remove Duplicates | `nums[i] != nums[j-1]` | `nums[j] = nums[i]` | Discarded values don't matter |
| LC 27 Remove Element | `nums[i] != val` | `nums[j] = nums[i]` | Discarded values don't matter |
| LC 283 Move Zeroes | `nums[i] != 0` | **swap** | Zeros must be preserved on the right |
| **LC 905 Sort By Parity** | `nums[i] % 2 == 0` | **swap** | Odds must be preserved on the right |

**Rule:** If the "rejected" elements must still exist somewhere in the array → **swap**. If they can be thrown away → **overwrite**.

---

## Visual: What the Swap Achieves

Think of the array as two zones during the loop:

```
Index :  [   0 .. left-1   ] [  left .. right-1  ] [ right .. n-1 ]
State :  evens collected ✅   odds pushed back 🔀    not yet seen ⏳
```

- `left` marks the boundary between evens and odds.
- When we find an even at `right`, we swap it into `left` — pushing the odd element (that was at `left`) out to `right`.
- After the swap, `left` advances, growing the even zone by 1.

---

## Why Your Solution Is Actually Better Than LC 26/27 Style Here

LC 905 needs **both groups preserved**. If you tried the "overwrite" approach:

```java
if (numbers[i] % 2 == 0) {
    numbers[left] = numbers[i];   // ⚠️ overwrites the odd number!
    left++;
}
```

You'd **lose the odd values** — they'd be overwritten before being moved to the right. So **swap is mandatory** here. Your instinct to use swap is exactly right.

---

## Complexity

| Metric | Value |
| :--- | :--- |
| **Time** | O(n) — single pass |
| **Space** | O(1) — in-place |
| **Stability** | ❌ Not stable — relative order within evens/odds may change (LeetCode 905 doesn't require stability) |

Note: If the problem required **stable** partition (evens in original order, odds in original order), you'd need a different approach — the two-pointer swap version is **not stable**. But LC 905 accepts any arrangement, so your solution is perfect.

---

## TL;DR

Your solution is a textbook application of the same template:

```java
int left = 0;
for (int right = 0; right < n; right++) {
    if (<keep condition>) {
        swap(nums[left], nums[right]);
        left++;
    }
}
```

Only three things change per problem:
1. **Variable names** (`left`/`right` vs `j`/`i` vs `count`/`i`) — cosmetic.
2. **The condition** (`% 2 == 0` here).
3. **Swap vs overwrite** — depends on whether rejected elements must be preserved.

You nailed it. 🎯


[Sort Array by Parity - Leetcode 905 - Python](https://www.youtube.com/watch?v=QC4c9fyr8As)