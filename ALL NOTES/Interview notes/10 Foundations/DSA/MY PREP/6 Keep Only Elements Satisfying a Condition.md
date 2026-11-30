---
notion_page_id: 3f5db6aa-17a8-8185-871d-f944385eb643
---
# Keep Only Elements Satisfying a Condition — Same Template

This is the **most general form** of the two-pointer template. "Remove Element" (LC 27) is just a special case of this where the condition is "not equal to a target value."

---

## The Generic Template

```java
int j = 0;                                // write position (left zone boundary)
for (int i = 0; i < nums.length; i++) {   // scan every element
    if (<predicate on nums[i]>) {         // does this element satisfy the condition?
        nums[j] = nums[i];                // keep it: write to left zone
        j++;                              // grow the kept region
    }
}
return j;                                 // size of kept region
```

**Key idea:** `j` is the "write head." Every element that passes the predicate gets copied to position `j`, then `j` advances. Elements that fail are simply skipped. The kept elements stay in their **original relative order**.

---

## Dry Run 1: Keep Only Even Numbers

### Input

`nums = [3, 8, 5, 10, 7, 4, 9, 2]`

Condition: `nums[i] % 2 == 0`

### Initial State — `j = 0`, `i = 0`

```
Index :   0    1    2    3    4    5    6    7
Value :   3    8    5   10    7    4    9    2
          j
          i
```

### Iteration-by-Iteration

**`i = 0`** — `nums[0] = 3` → `3 % 2 == 0`? **No** → skip

```
Index :   0    1    2    3    4    5    6    7
Value :   3    8    5   10    7    4    9    2
          j
               i
```

**`i = 1`** — `nums[1] = 8` → **Yes** → `nums[0] = 8`, `j = 1`

```
Index :   0    1    2    3    4    5    6    7
Value :   8    8    5   10    7    4    9    2
               j
               i
```

**`i = 2`** — `nums[2] = 5` → **No** → skip

```
Index :   0    1    2    3    4    5    6    7
Value :   8    8    5   10    7    4    9    2
               j
                    i
```

**`i = 3`** — `nums[3] = 10` → **Yes** → `nums[1] = 10`, `j = 2`

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    5   10    7    4    9    2
                    j
                    i
```

**`i = 4`** — `nums[4] = 7` → **No** → skip

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    5   10    7    4    9    2
                    j
                         i
```

**`i = 5`** — `nums[5] = 4` → **Yes** → `nums[2] = 4`, `j = 3`

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    4   10    7    4    9    2
                         j
                         i
```

**`i = 6`** — `nums[6] = 9` → **No** → skip

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    4   10    7    4    9    2
                         j
                              i
```

**`i = 7`** — `nums[7] = 2` → **Yes** → `nums[3] = 2`, `j = 4`

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    4    2    7    4    9    2
                              j
                              i
```

### Final State — `j = 4`

```
Index :   0    1    2    3    4    5    6    7
Value :   8   10    4    2    7    4    9    2
                              j
         └─── kept (even) ────┘  └─ ignored ─┘
```

**Return `j = 4`** → kept elements = `[8, 10, 4, 2]` (all evens, in original order).

---

## Dry Run 2: Keep Only Elements Greater Than 5

### Input

`nums = [3, 8, 5, 10, 7, 4, 9, 2]`

Condition: `nums[i] > 5`

### Quick Reference Table

| Step | `i` | `nums[i]` | `> 5`? | Action | `j` after | Array State |
|------|-----|-----------|--------|--------|-----------|-------------|
| 0 | 0 | 3 | No | skip | 0 | `[3,8,5,10,7,4,9,2]` |
| 1 | 1 | 8 | Yes | `nums[0]=8` | 1 | `[8,8,5,10,7,4,9,2]` |
| 2 | 2 | 5 | No | skip | 1 | `[8,8,5,10,7,4,9,2]` |
| 3 | 3 | 10 | Yes | `nums[1]=10` | 2 | `[8,10,5,10,7,4,9,2]` |
| 4 | 4 | 7 | Yes | `nums[2]=7` | 3 | `[8,10,7,10,7,4,9,2]` |
| 5 | 5 | 4 | No | skip | 3 | `[8,10,7,10,7,4,9,2]` |
| 6 | 6 | 9 | Yes | `nums[3]=9` | 4 | `[8,10,7,9,7,4,9,2]` |
| 7 | 7 | 2 | No | skip | 4 | `[8,10,7,9,7,4,9,2]` |

**Return `j = 4`** → kept elements = `[8, 10, 7, 9]`.

---

## Dry Run 3: Remove Element (LC 27) — Same Template, Different Condition

### Input

`nums = [0,1,2,2,3,0,4,2]`, `val = 2`

Condition: `nums[i] != val`

### Quick Reference Table

| Step | `i` | `nums[i]` | `!= val`? | Action | `j` after | Array State |
|------|-----|-----------|-----------|--------|-----------|-------------|
| 0 | 0 | 0 | Yes | `nums[0]=0` | 1 | `[0,1,2,2,3,0,4,2]` |
| 1 | 1 | 1 | Yes | `nums[1]=1` | 2 | `[0,1,2,2,3,0,4,2]` |
| 2 | 2 | 2 | No | skip | 2 | `[0,1,2,2,3,0,4,2]` |
| 3 | 3 | 2 | No | skip | 2 | `[0,1,2,2,3,0,4,2]` |
| 4 | 4 | 3 | Yes | `nums[2]=3` | 3 | `[0,1,3,2,3,0,4,2]` |
| 5 | 5 | 0 | Yes | `nums[3]=0` | 4 | `[0,1,3,0,3,0,4,2]` |
| 6 | 6 | 4 | Yes | `nums[4]=4` | 5 | `[0,1,3,0,4,0,4,2]` |
| 7 | 7 | 2 | No | skip | 5 | `[0,1,3,0,4,0,4,2]` |

**Return `j = 5`** → kept elements = `[0, 1, 3, 0, 4]`.

---

## The Unified Mental Model

Think of the array as having **three zones** at any moment:

```
Index :  [  0 .. j-1  ] [  j .. i-1  ] [  i .. n-1  ]
State :  kept (✔)        rejected (✘)    not yet seen (⏳)
```

- **Left zone (0 to j-1):** elements that **passed** the predicate. These are the survivors.
- **Middle zone (j to i-1):** elements that **failed** the predicate. They get overwritten.
- **Right zone (i to n-1):** not yet processed.

Each iteration moves `i` forward by 1. If the element passes, we copy it into the left zone (at index `j`) and grow the left zone. If it fails, we just move on. The middle zone shrinks implicitly as the left zone grows.

---

## Complexity

| Metric | Value | Reason |
|--------|-------|--------|
| **Time** | O(n) | One pass, each element inspected once |
| **Space** | O(1) | Two integer pointers, in-place |
| **Stability** | ✅ | Kept elements preserve original order |

---

## Beyond Arrays: Same Template on Lists and Streams

The template generalizes beyond arrays. In Java, you can use it on any indexed collection, or use `removeIf` (which internally does something similar):

```java
// On an ArrayList
List<Integer> list = new ArrayList<>(List.of(3, 8, 5, 10, 7, 4, 9, 2));
list.removeIf(n -> n % 2 != 0);  // keep only evens
// list = [8, 10, 4, 2]
```

For a **stream** version (not in-place):

```java
List<Integer> evens = nums.stream()
    .filter(n -> n % 2 == 0)
    .collect(Collectors.toList());
```

The array template is the **low-level, in-place version** of the same idea — `filter` in functional programming.

---

## Summary: One Template, Infinite Conditions

| Problem | Condition | What Survives |
|---------|-----------|---------------|
| Remove Element (LC 27) | `nums[i] != val` | All values except `val` |
| Remove Duplicates (LC 26) | `nums[i] != nums[j-1]` | Unique values |
| Move Zeroes (LC 283) | `nums[i] != 0` | Non-zeros (with swap) |
| Keep Evens | `nums[i] % 2 == 0` | Even numbers |
| Keep Greater Than K | `nums[i] > K` | Values above K |
| Keep in Range [L, R] | `nums[i] >= L && nums[i] <= R` | Values in range |
| Keep Non-Negative | `nums[i] >= 0` | Non-negative values |
| Keep Uppercase Letters | `Character.isUpperCase(nums[i])` | Uppercase chars |

The two-pointer template is the **canonical in-place filter**. Every "remove X" or "keep Y" problem on a sorted or unsorted array reduces to plugging the right predicate into the same four lines of code.