---
notion_page_id: 3f5db6aa-17a8-8148-ae91-c58ab695882e
---
# Move Zeroes — Partition Elements (Same Template)

This problem uses the **exact same two-pointer template** as Remove Duplicates. The only differences are the **condition** and the **action**.

### The Code

```java
int j = 0;
for (int i = 0; i < nums.length; i++) {
    if (nums[i] != 0) {        // condition changed
        int temp = nums[i];    // action changed: swap
        nums[i] = nums[j];
        nums[j] = temp;
        j++;
    }
}
return j;
```

### The Shared Template

| Piece | Remove Duplicates | Move Zeroes |
|-------|-------------------|-------------|
| `j` starts at | `1` | `0` |
| Loop `i` starts at | `1` | `0` |
| Condition | `nums[i] != nums[j-1]` | `nums[i] != 0` |
| Action | `nums[j] = nums[i]; j++` | `swap(nums[i], nums[j]); j++` |
| Meaning of `j` | count of uniques | count of non-zeros |

The skeleton is identical:
```java
int j = <start>;
for (int i = <start>; i < nums.length; i++) {
    if (<condition on nums[i]>) {
        <place nums[i] at position j>;
        j++;
    }
}
return j;
```

### Key Variables

| Variable | Role |
|----------|------|
| `i` | **Fast pointer** — scans every element |
| `j` | **Slow pointer** — marks where the next non-zero should go |
| `[0 .. j-1]` | The **kept region** (all non-zeros so far) |
| `[j .. i-1]` | The **zero region** (all zeros pushed back) |

The array is **partitioned** into two regions: non-zeros on the left, zeros on the right.

### Pointer Placement Rule (important!)

In every diagram below:
- `i` sits under **index `i`**
- `j` sits under **index `j`**

All pointers use their **current** values, never previous ones.

---

### Input

`nums = [0, 1, 0, 3, 12]`

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
```

---

### Initial State — `j = 0`, `i = 0`

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
          j
          i
```

---

### Iteration 1 — `i = 0`

- Condition: `nums[i] = nums[0] = 0` → `0 != 0` is **false** → skip
- `j` unchanged (`j = 0`)

```
Index :   0    1    2    3    4
Value :   0    1    0    3   12
          j
          i
```

---

### Iteration 2 — `i = 1`

- Condition: `nums[i] = nums[1] = 1` → `1 != 0` is **true**
- Swap `nums[i]` with `nums[j]`: swap `nums[1]` and `nums[0]`
- `nums = [1, 0, 0, 3, 12]`, then `j++` → `j = 1`

After this step: `j = 1`, `i = 1`

```
Index :   0    1    2    3    4
Value :   1    0    0    3   12
          j
          i
```

---

### Iteration 3 — `i = 2`

- Condition: `nums[i] = nums[2] = 0` → `0 != 0` is **false** → skip
- `j` unchanged (`j = 1`)

```
Index :   0    1    2    3    4
Value :   1    0    0    3   12
          j    i
```

---

### Iteration 4 — `i = 3`

- Condition: `nums[i] = nums[3] = 3` → `3 != 0` is **true**
- Swap `nums[i]` with `nums[j]`: swap `nums[3]` and `nums[1]`
- `nums = [1, 3, 0, 0, 12]`, then `j++` → `j = 2`

After this step: `j = 2`, `i = 3`

```
Index :   0    1    2    3    4
Value :   1    3    0    0   12
               j         i
```

---

### Iteration 5 — `i = 4`

- Condition: `nums[i] = nums[4] = 12` → `12 != 0` is **true**
- Swap `nums[i]` with `nums[j]`: swap `nums[4]` and `nums[2]`
- `nums = [1, 3, 12, 0, 0]`, then `j++` → `j = 3`

After this step: `j = 3`, `i = 4`

```
Index :   0    1    2    3    4
Value :   1    3   12    0    0
                    j    i
```

Loop ends because `i` becomes `5`, which is not `< 5`.

---

### Final State — `j = 3`

```
Index :   0    1    2    3    4
Value :   1    3   12    0    0
                    j
         └─ non-zeros ─┘ └ zeros ┘
```

**Return `j = 3`** → the first 3 elements `[1, 3, 12]` are the non-zeros, and the rest are zeros.

---

### Quick Reference Table

| Step | i | nums[i] | `!= 0`? | Action | j after | Array after |
|------|---|---------|---------|--------|---------|-------------|
| 1 | 0 | 0 | No | skip | 0 | `[0, 1, 0, 3, 12]` |
| 2 | 1 | 1 | Yes | swap `i=1, j=0` | 1 | `[1, 0, 0, 3, 12]` |
| 3 | 2 | 0 | No | skip | 1 | `[1, 0, 0, 3, 12]` |
| 4 | 3 | 3 | Yes | swap `i=3, j=1` | 2 | `[1, 3, 0, 0, 12]` |
| 5 | 4 | 12 | Yes | swap `i=4, j=2` | 3 | `[1, 3, 12, 0, 0]` |

---

### Why It Works

- `j` always points to the **first zero** in the current array (the boundary between non-zeros and zeros).
- When we find a non-zero at `i`, we **swap** it with the zero at `j`, moving the non-zero into the kept region.
- After the swap, `j` moves right, and `i` continues scanning.
- Result: all non-zeros are at the front (in original relative order), all zeros at the back.

### Why Swap (not overwrite)?

- In Remove Duplicates, we only **write forward** (`nums[j] = nums[i]`) because trailing values are garbage anyway.
- In Move Zeroes, the values we skip (`0`) must be **preserved** and placed at the end — so we **swap** to push them rightward.

### Complexity

- **Time:** O(n) — single pass
- **Space:** O(1) — in-place, two integer pointers
- **Stability:** non-zero elements keep their original relative order ✅

### Same Template — Other Problems

| Problem | Condition | Action |
|---------|-----------|--------|
| Remove Duplicates (sorted) | `nums[i] != nums[j-1]` | `nums[j] = nums[i]; j++` |
| Move Zeroes | `nums[i] != 0` | `swap(nums[i], nums[j]); j++` |
| Remove Element | `nums[i] != val` | `nums[j] = nums[i]; j++` |
| Partition by parity (evens first) | `nums[i] % 2 == 0` | `swap(nums[i], nums[j]); j++` |

Once you learn the template, the only thing you change is the **condition** and the **action**.