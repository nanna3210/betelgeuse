---
notion_page_id: 3f5db6aa-17a8-8101-aa1d-d060b30d6aa3
---
# Dry Run: Remove Duplicates from Sorted Array

This code implements the **two-pointer technique** to remove duplicates from a sorted array in-place.

### The Code

```java
int j = 1;
for (int i = 1; i < nums.length; i++) {
    if (nums[i] != nums[j - 1]) {
        nums[j] = nums[i];
        j++;
    }
}
return j;
```

### Key Variables

| Variable | Role |
|----------|------|
| `i` | **Fast pointer** — scans every element |
| `j` | **Slow pointer** — marks where the next unique element should go |
| `j - 1` | Index of the **last confirmed unique** element |

Since the array is **sorted**, duplicates are adjacent. `j - 1` always points to the last unique value we've kept, so we compare each new element against it.

### Pointer Placement Rule (important!)

In every diagram below:
- `i` sits under **index `i`**
- `j` sits under **index `j`**
- `j-1` sits under **index `j-1`**

All pointers use their **current** values, never previous ones.

---

### Input

`nums = [1, 1, 2, 2, 3, 4, 4]`

```
Index :   0    1    2    3    4    5    6
Value :   1    1    2    2    3    4    4
```

---

### Initial State — `j = 1`, `i = 1`

`j - 1 = 0`, `j = 1`, `i = 1`

```
Index :   0    1    2    3    4    5    6
Value :   1    1    2    2    3    4    4
          j-1  j
               i
```

---

### Iteration 1 — `i = 1`

- Compare `nums[i] = nums[1] = 1` with `nums[j-1] = nums[0] = 1`
- `1 != 1` → **false** → duplicate, skip
- `j` unchanged (`j = 1`)

```
Index :   0    1    2    3    4    5    6
Value :   1    1    2    2    3    4    4
          j-1  j
               i
```

---

### Iteration 2 — `i = 2`

- Compare `nums[i] = nums[2] = 2` with `nums[j-1] = nums[0] = 1`
- `2 != 1` → **true** → `nums[j] = nums[i]` → `nums[1] = 2`, then `j++` → `j = 2`

After this step: `j - 1 = 1`, `j = 2`, `i = 2`

```
Index :   0    1    2    3    4    5    6
Value :   1    2    2    2    3    4    4
               j-1  j
                    i
```

---

### Iteration 3 — `i = 3`

- Compare `nums[i] = nums[3] = 2` with `nums[j-1] = nums[1] = 2`
- `2 != 2` → **false** → duplicate, skip
- `j` unchanged (`j = 2`)

```
Index :   0    1    2    3    4    5    6
Value :   1    2    2    2    3    4    4
               j-1  j    i
```

---

### Iteration 4 — `i = 4`

- Compare `nums[i] = nums[4] = 3` with `nums[j-1] = nums[1] = 2`
- `3 != 2` → **true** → `nums[j] = nums[i]` → `nums[2] = 3`, then `j++` → `j = 3`

After this step: `j - 1 = 2`, `j = 3`, `i = 4`

```
Index :   0    1    2    3    4    5    6
Value :   1    2    3    2    3    4    4
                    j-1  j    i
```

---

### Iteration 5 — `i = 5`

- Compare `nums[i] = nums[5] = 4` with `nums[j-1] = nums[2] = 3`
- `4 != 3` → **true** → `nums[j] = nums[i]` → `nums[3] = 4`, then `j++` → `j = 4`

After this step: `j - 1 = 3`, `j = 4`, `i = 5`

```
Index :   0    1    2    3    4    5    6
Value :   1    2    3    4    3    4    4
                         j-1  j    i
```

---

### Iteration 6 — `i = 6`

- Compare `nums[i] = nums[6] = 4` with `nums[j-1] = nums[3] = 4`
- `4 != 4` → **false** → duplicate, skip
- `j` unchanged (`j = 4`)

```
Index :   0    1    2    3    4    5    6
Value :   1    2    3    4    3    4    4
                         j-1  j    i
```

Loop ends because `i` becomes `7`, which is not `< 7`.

---

### Final State — `j = 4`

```
Index :   0    1    2    3    4    5    6
Value :   1    2    3    4    3    4    4
                         j-1  j
         └─── unique ────┘   └─ ignored ─┘
```

**Return `j = 4`** → the first 4 elements `[1, 2, 3, 4]` are the unique values.

---

### Quick Reference Table

| Step | i | nums[i] | nums[j-1] | Equal? | Action | j after |
|------|---|---------|-----------|--------|--------|---------|
| 1 | 1 | 1 | 1 | Yes | skip | 1 |
| 2 | 2 | 2 | 1 | No | `nums[1] = 2` | 2 |
| 3 | 3 | 2 | 2 | Yes | skip | 2 |
| 4 | 4 | 3 | 2 | No | `nums[2] = 3` | 3 |
| 5 | 5 | 4 | 3 | No | `nums[3] = 4` | 4 |
| 6 | 6 | 4 | 4 | Yes | skip | 4 |

---

### Why It Works

- Since the array is **sorted**, all duplicates of a value are **contiguous**.
- `j - 1` always holds the **last unique value** placed so far.
- If `nums[i]` differs from `nums[j-1]`, it's a **new unique value** → write it at position `j`.
- If equal, it's a duplicate → skip.
- `j` ends up being the count of unique elements.

### Complexity

- **Time:** O(n) — single pass
- **Space:** O(1) — in-place, only two integer pointers

### Important Caveat

This only works on a **sorted** array. If the input isn't sorted, duplicates won't be adjacent and this logic fails.