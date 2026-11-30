---
notion_page_id: 3f5db6aa-17a8-8132-9df8-ce64e9777202
---
# How the Two-Pointer Template Solves "Partition Elements"

The two-pointer template is essentially a **generic partition algorithm**. It splits an array into two regions based on any predicate — without extra memory and in a single pass.

---

## The Core Idea of Partitioning

Partitioning = **rearranging an array into two zones** based on a rule:

```
[  elements satisfying condition  |  elements NOT satisfying condition  ]
          (left zone)                          (right zone)
```

Examples:

| Problem | Condition (keep on left) | Right zone gets |
|---------|--------------------------|-----------------|
| Move Zeroes | `nums[i] != 0` | zeros |
| Move Negatives | `nums[i] >= 0` | negatives |
| Evens First | `nums[i] % 2 == 0` | odds |
| Remove Element | `nums[i] != val` | `val`s |
| Remove Duplicates | `nums[i] != nums[j-1]` | duplicates |
| Partition Colors (Dutch flag) | `nums[i] < pivot` | `>= pivot` |

All of these use the **same skeleton** with a different condition.

---

## The Generic Template

```java
int j = 0;                               // boundary of the left zone
for (int i = 0; i < nums.length; i++) {  // i scans every element
    if (<condition on nums[i]>) {        // should this go to the left?
        swap(nums[i], nums[j]);          // send it to the left zone
        j++;                             // grow the left zone
    }
}
return j;                                // size of the left zone
```

### The Invariant (what's always true during the loop)

At the start of every iteration:

```
Index :  [   0 .. j-1   ] [   j .. i-1   ] [   i .. n-1   ]
State :  satisfies cond.   fails cond.      not yet seen
         (left zone)       (right zone)     (unprocessed)
```

- **Left of `j`** → elements that satisfy the condition ✅
- **Between `j` and `i-1`** → elements that fail the condition ❌
- **At or after `i`** → not processed yet ⏳

`j` is the **boundary** between the two zones. `i` is the **scanner**.

---

## Dry Run: Move Zeroes (Partition Example)

### Input

`nums = [0, 1, 0, 3, 12]`

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
```

### Initial State — `j = 0`, `i = 0`

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
          j
          i
         [left=empty][right=empty][unprocessed = all]
```

---

### Iteration 1 — `i = 0`

Condition: `nums[0] = 0` → `0 != 0` is **false** → skip.

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
          j
          i
         [left=empty][right=0][unprocessed = 1,0,3,12]
```

---

### Iteration 2 — `i = 1`

Condition: `nums[1] = 1` → `1 != 0` is **true** → swap `nums[1]` and `nums[0]`, then `j++`.

`nums = [1, 0, 0, 3, 12]`, `j = 1`

```
Index :   0    1    2    3    4
Value :   1    0    0    3   12
          j
          i
         [left=1][right=0][unprocessed = 0,3,12]
```

---

### Iteration 3 — `i = 2`

Condition: `nums[2] = 0` → **false** → skip.

```
Index :   0    1    2    3    4
Value :   1    0    0    3   12
          j    i
         [left=1][right=0,0][unprocessed = 3,12]
```

---

### Iteration 4 — `i = 3`

Condition: `nums[3] = 3` → **true** → swap `nums[3]` and `nums[1]`, then `j++`.

`nums = [1, 3, 0, 0, 12]`, `j = 2`

```
Index :   0    1    2    3    4
Value :   1    3    0    0   12
               j         i
         [left=1,3][right=0,0][unprocessed = 12]
```

---

### Iteration 5 — `i = 4`

Condition: `nums[4] = 12` → **true** → swap `nums[4]` and `nums[2]`, then `j++`.

`nums = [1, 3, 12, 0, 0]`, `j = 3`

```
Index :   0    1    2    3    4
Value :   1    3   12    0    0
                    j    i
         [left=1,3,12][right=0,0][unprocessed = empty]
```

Loop ends (`i = 5` is not `< 5`).

---

### Final State — `j = 3`

```
Index :   0    1    2    3    4
Value :   1    3   12    0    0
                    j
         └── satisfies cond. ──┘  └─ fails cond. ─┘
```

- Left zone = `[1, 3, 12]` (non-zeros), size `j = 3`
- Right zone = `[0, 0]` (zeros)

---

## Why Swap Instead of Overwrite?

Two strategies depending on whether the **right zone must be preserved**:

| Strategy | When to use | Code |
|----------|-------------|------|
| **Overwrite** | Right-zone values can be discarded | `nums[j] = nums[i]; j++` |
| **Swap** | Right-zone values must be kept (just moved) | `swap(nums[i], nums[j]); j++` |

- **Remove Duplicates / Remove Element** → overwrite (we don't care about trailing garbage).
- **Move Zeroes / Move Negatives / Evens First** → swap (we must keep the pushed elements).

---

## Visual Summary: The Partition in Action

```
Step 0:  [ 0 | 1   0   3  12 ]        j=0, left=[], right=[]
Step 1:  [ 0 | 1   0   3  12 ]        j=0, skip 0
Step 2:  [ 1 | 0   0   3  12 ]        j=1, swap, left=[1]
Step 3:  [ 1 | 0   0   3  12 ]        j=1, skip 0
Step 4:  [ 1   3 | 0   0  12 ]        j=2, swap, left=[1,3]
Step 5:  [ 1   3  12 | 0   0 ]        j=3, swap, left=[1,3,12]
Final:   [ 1   3  12 | 0   0 ]        left zone size = 3
```

The `|` shows where `j` is — the boundary between the two zones.

---

## Why the Template Works for ALL Partition Problems

1. **`j` always tracks the boundary** between "good" and "bad" elements.
2. **`i` scans each element once** — every element is inspected exactly once.
3. **Condition decides the zone** — if true, element belongs on the left; if false, it stays on the right.
4. **Swap preserves both zones** — no element is lost.
5. **Single pass, O(1) space** — no auxiliary arrays or extra loops.

Because partitioning only needs to know "does this element satisfy the rule?", the **same template fits every partition problem** — you just plug in a different condition and choose swap vs overwrite.

---

## Complexity

| Metric | Value | Reason |
|--------|-------|--------|
| **Time** | O(n) | Each element visited once |
| **Space** | O(1) | Only two integer pointers |
| **Stability** | ✅ Yes (with swap) | Relative order within each zone is preserved |

---

## Common Partition Problems Using This Template

```java
// 1. Move Zeroes
if (nums[i] != 0) { swap(nums, i, j); j++; }

// 2. Move Negatives to Right
if (nums[i] >= 0) { swap(nums, i, j); j++; }

// 3. Evens First
if (nums[i] % 2 == 0) { swap(nums, i, j); j++; }

// 4. Remove Element (overwrite)
if (nums[i] != val) { nums[j] = nums[i]; j++; }

// 5. Remove Duplicates from Sorted Array (overwrite)
if (nums[i] != nums[j-1]) { nums[j] = nums[i]; j++; }

// 6. Partition by Threshold (<= pivot on left)
if (nums[i] <= pivot) { swap(nums, i, j); j++; }
```

**One template. Infinite variations.** That's the power of the two-pointer partition pattern.