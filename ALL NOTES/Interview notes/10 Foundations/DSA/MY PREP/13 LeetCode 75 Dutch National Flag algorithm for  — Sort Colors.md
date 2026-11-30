---
notion_page_id: 3f5db6aa-17a8-812f-a4c9-cd5e31eff134
---
```java
   public void sortColors(int[] nums) {
        int low = 0;
        int mid = 0;
        int high = nums.length-1;
        while(mid<=high){
            if(nums[mid] == 0 ){
                int temp = nums[low];
                nums[low] = nums[mid];
                nums[mid] = temp;
                low++;
                mid++;
            }
            else if(nums[mid]==1){
                mid++;
            }
            else{
                int temp = nums[high];
                nums[high]= nums[mid];
                nums[mid]= temp ;
                high--;
            }
        }
    }
}
```

The **Dutch National Flag (DNF) Problem** (LeetCode 75: _Sort Colors_) asks us to sort an array containing only `0`s, `1`s, and `2`s in a single pass, using $\mathcal{O}(1)$ extra memory and in-place swapping.
Your solution is the optimal $\mathcal{O}(n)$ time and $\mathcal{O}(1)$ space solution.
### The 3-Pointer Invariant Mechanics
The algorithm maintains 4 regions in the array using three pointers (`low`, `mid`, `high`):
```
[0 ... low-1]  -> All 0s
[low ... mid-1] -> All 1s
[mid ... high]  -> Unprocessed / Unknown elements
[high+1 ... n-1]-> All 2s
```
- **`0` found at `mid`:** Swap `nums[mid]` with `nums[low]`. Increment both `low++` and `mid++`.
- **`1` found at `mid`:** It’s in the correct middle section. Just increment `mid++`.
- **`2` found at `mid`:** Swap `nums[mid]` with `nums[high]`. Decrement `high--`. **Do NOT increment `mid`!**
### Why `mid` is NOT Incremented on `high--`?
When you swap `nums[mid]` with `nums[high]`, you move the known `2` to the right end where it belongs. However, **you do not know what value was at `nums[high]` before the swap**.
1. The value swapped into `nums[mid]` comes from the **unprocessed region** (`[mid ... high]`).
2. It could be a `0`, a `1`, or another `2`.
3. If you incremented `mid++` immediately after swapping with `high`, you would skip checking this newly swapped element at `mid`.
4. **Contrast with `low` swap:** Elements to the left of `mid` (at `low`) have already been examined and are guaranteed to be `1`s. So after swapping with `low`, you know `nums[mid]` contains a `1`, making it safe to increment `mid++`.
### Step-by-Step Dry Run
Let's trace `nums = [2, 0, 2, 1, 1, 0]`.
Initial state: `low = 0`, `mid = 0`, `high = 5`
#### Step 1
- `nums[mid]` is `nums[0] = 2`.
- Branch: `else` (`num == 2`).
- Swap `nums[mid]` (index 0) and `nums[high]` (index 5).
- Array becomes: `[0, 0, 2, 1, 1, 2]`
- `high--` $\rightarrow$ `4`. **(`mid` stays `0`)**.
#### Step 2
- `nums[mid]` is `nums[0] = 0` (the value swapped in from index 5).
- Branch: `nums[mid] == 0`.
- Swap `nums[low]` (index 0) and `nums[mid]` (index 0).
- Array stays: `[0, 0, 2, 1, 1, 2]`
- `low++` $\rightarrow$ `1`, `mid++` $\rightarrow$ `1`.
#### Step 3
- `nums[mid]` is `nums[1] = 0`.
- Branch: `nums[mid] == 0`.
- Swap `nums[low]` (index 1) and `nums[mid]` (index 1).
- Array stays: `[0, 0, 2, 1, 1, 2]`
- `low++` $\rightarrow$ `2`, `mid++` $\rightarrow$ `2`.
#### Step 4
- `nums[mid]` is `nums[2] = 2`.
- Branch: `else` (`num == 2`).
- Swap `nums[mid]` (index 2) and `nums[high]` (index 4).
- Array becomes: `[0, 0, 1, 1, 2, 2]`
- `high--` $\rightarrow$ `3`. **(`mid` stays `2`)**.
#### Step 5
- `nums[mid]` is `nums[2] = 1` (the value swapped in from index 4).
- Branch: `nums[mid] == 1`.
- `mid++` $\rightarrow$ `3`.
#### Step 6
- `nums[mid]` is `nums[3] = 1`.
- Branch: `nums[mid] == 1`.
- `mid++` $\rightarrow$ `4`.
#### Termination
- Loop condition `mid <= high` becomes `4 <= 3` (False).
- Final array: `[0, 0, 1, 1, 2, 2]`
### Complexity
- **Time Complexity:** $\mathcal{O}(n)$ — Each element is visited at most once; pointers move closer to each other every iteration.
- **Space Complexity:** $\mathcal{O}(1)$ — In-place array modification.

# Dutch National Flag — Notes

**Problem:** Sort an array of `0s`, `1s`, `2s` in one pass, in-place.

**Example:** `[2, 0, 2, 1, 1, 0]` → `[0, 0, 1, 1, 2, 2]`

---

## The Idea

Maintain **3 pointers** that divide the array into **4 regions**:

```
[ 0 .. low-1 ]   [ low .. mid-1 ]   [ mid .. high ]   [ high+1 .. n-1 ]
     0s                1s               UNKNOWN              2s
   ✅ done          ✅ done            ❓ to check        ✅ done
```

- `low` → boundary of `0s` region (start of `1s`)
- `mid` → scanner (start of unknown region)
- `high` → end of unknown region (start of `2s`)

Loop runs while `mid <= high` (i.e., while unknown region is non-empty).

---

## The Code

```java
public void dutchFlag(int[] nums) {
    int low = 0, mid = 0, high = nums.length - 1;
    while (mid <= high) {
        if (nums[mid] == 0) {
            // 0 belongs in region A → swap with low
            swap(nums, low, mid);
            low++;
            mid++;               // ✅ safe
        } else if (nums[mid] == 1) {
            // 1 already in correct region B
            mid++;               // ✅ safe
        } else { // nums[mid] == 2
            // 2 belongs in region C → swap with high
            swap(nums, mid, high);
            high--;              // ❌ do NOT mid++
        }
    }
}

private void swap(int[] a, int i, int j) {
    int t = a[i]; a[i] = a[j]; a[j] = t;
}
```

---

## ⭐ The KEY Rule: When to `mid++` vs NOT

| Case | Swap with | What arrives at `mid`? | `mid++`? |
|---|---|---|---|
| `nums[mid] == 0` | `low` | A **known** element (a `1`, already processed) | ✅ Yes |
| `nums[mid] == 1` | nothing | Itself, already known | ✅ Yes |
| `nums[mid] == 2` | `high` | An **UNKNOWN** element from `[mid..high]` | ❌ No |

**Why no `mid++` on case 2?**
The element that lands at `mid` came from the **unexplored region** — we don't know if it's `0`, `1`, or `2`. So we must re-examine it. If we advance `mid`, we **skip** it → bug.

**Why `mid++` is safe on case 0?**
The element that lands at `mid` came from `low`, which was in the **already-processed `1s` region** — a known quantity.

---

## Dry Run: `[2, 0, 2, 1, 1, 0]`

**Initial:** `low=0, mid=0, high=5`

### Step 1
```
Index:   0   1   2   3   4   5
Value: [ 2,  0,  2,  1,  1,  0 ]
         ↑                   ↑
        mid                 high
        low
```
`nums[mid] = 2` → swap `mid` ↔ `high`, `high--`

```
Value: [ 0,  0,  2,  1,  1,  2 ]
low=0, mid=0, high=4     ← mid NOT incremented
```

### Step 2
```
Value: [ 0,  0,  2,  1,  1,  2 ]
         ↑               ↑
        mid             high
        low
```
`nums[mid] = 0` → swap `mid` ↔ `low` (no-op), `low++, mid++`

```
Value: [ 0,  0,  2,  1,  1,  2 ]
low=1, mid=1, high=4
```

### Step 3
```
Value: [ 0,  0,  2,  1,  1,  2 ]
             ↑           ↑
            mid         high
            low
```
`nums[mid] = 0` → swap `mid` ↔ `low` (no-op), `low++, mid++`

```
Value: [ 0,  0,  2,  1,  1,  2 ]
low=2, mid=2, high=4
```

### Step 4
```
Value: [ 0,  0,  2,  1,  1,  2 ]
                 ↑       ↑
                mid     high
                low
```
`nums[mid] = 2` → swap `mid` ↔ `high`, `high--`

```
Value: [ 0,  0,  1,  1,  2,  2 ]
low=2, mid=2, high=3     ← mid NOT incremented
```

### Step 5
```
Value: [ 0,  0,  1,  1,  2,  2 ]
                 ↑   ↑
                mid high
                low
```
`nums[mid] = 1` → `mid++`

```
Value: [ 0,  0,  1,  1,  2,  2 ]
low=2, mid=3, high=3
```

### Step 6
```
Value: [ 0,  0,  1,  1,  2,  2 ]
                     ↑
                    mid
                    high
```
`nums[mid] = 1` → `mid++`

```
Value: [ 0,  0,  1,  1,  2,  2 ]
low=2, mid=4, high=3
```

### Step 7
`mid (4) > high (3)` → **loop ends** ✅

---

## Full Trace Table

| Step | `low` | `mid` | `high` | `nums[mid]` | Action | Array |
|------|-------|-------|--------|-------------|--------|-------|
| 0 | 0 | 0 | 5 | 2 | swap mid↔high, `high--` | `[2,0,2,1,1,0]` |
| 1 | 0 | 0 | 4 | 0 | swap mid↔low, `low++, mid++` | `[0,0,2,1,1,2]` |
| 2 | 1 | 1 | 4 | 0 | swap mid↔low, `low++, mid++` | `[0,0,2,1,1,2]` |
| 3 | 2 | 2 | 4 | 2 | swap mid↔high, `high--` | `[0,0,1,1,2,2]` |
| 4 | 2 | 2 | 3 | 1 | `mid++` | `[0,0,1,1,2,2]` |
| 5 | 2 | 3 | 3 | 1 | `mid++` | `[0,0,1,1,2,2]` |
| 6 | 2 | 4 | 3 | — | end | `[0,0,1,1,2,2]` ✅ |

---

## Bug-Exposing Example: Why `mid++` matters

**Input:** `[1, 2, 0]`

### ✅ Correct run
| Step | low | mid | high | nums[mid] | Action | Array |
|------|-----|-----|------|-----------|--------|-------|
| 0 | 0 | 0 | 2 | 1 | `mid++` | `[1,2,0]` |
| 1 | 0 | 1 | 2 | 2 | swap mid↔high, `high--` | `[1,0,2]` |
| 2 | 0 | 1 | 1 | 0 | swap mid↔low, `low++, mid++` | `[0,1,2]` ✅ |

### ❌ Buggy run (if we `mid++` after swapping with `high`)
| Step | low | mid | high | nums[mid] | Action | Array |
|------|-----|-----|------|-----------|--------|-------|
| 0 | 0 | 0 | 2 | 1 | `mid++` | `[1,2,0]` |
| 1 | 0 | 1 | 2 | 2 | swap mid↔high, `high--`, **`mid++`** | `[1,0,2]` |
| 2 | 0 | 2 | 1 | — | end | `[1,0,2]` ❌ |

The `0` at index 1 was **skipped** → array not sorted.

---

## Mental Picture

```
Case nums[mid] == 0:              Case nums[mid] == 2:

 [1s..] [0] [unknown..]            [1s..] [2] [unknown..]
   ↑     ↑                            ↑     ↑
  low   mid                         mid   high

 swap → [0][1] [unknown..]         swap → [1s..] [X] [2]
              ↑                                   ↑
             mid                                   mid
       (element came from low,              (X came from high,
        already processed = 1)               UNKNOWN — must check)
             
 → mid++ ✅                         → do NOT mid++ ❌
```

---

## Remember

> **Swap with `low` → known value arrives → `mid++`**
> **Swap with `high` → unknown value arrives → `mid` stays**

---

## Quick Reference

- **Time:** O(n) — single pass
- **Space:** O(1) — in-place
- **Stable?** No (order of equal elements not preserved)
- **Loop condition:** `while (mid <= high)`
- **Applicable to:** Sort Colors (LC 75), and any 3-way partition with a pivot