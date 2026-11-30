---
notion_page_id: 3f5db6aa-17a8-8194-8b18-ff56b03853d8
---
# Two Pointers for Partitioning Problems (Java)

Partitioning problems ask you to **rearrange elements into groups** based on some condition, usually in-place and often in O(n) time. Two pointers are perfect for this.

---

## Core Idea

You maintain pointer(s) that mark **boundaries between regions**. As you scan, you swap elements so each element lands in its correct region.

---

## 1. TWO REGIONS (Binary Partition)

Think: "Everything satisfying condition X goes left; everything else goes right."

### Template
```java
public static int partition(int[] arr, Predicate<Integer> condition) {
    int left = 0;
    for (int right = 0; right < arr.length; right++) {
        if (condition.test(arr[right])) {
            int temp = arr[left];
            arr[left] = arr[right];
            arr[right] = temp;
            left++;
        }
    }
    return left; // boundary
}
```

**Key insight:** `left` marks the end of the "good" region. `right` scans everything. You swap whenever you find a "good" element out of place.

### Example: Sort Array By Parity
```java
public int[] sortArrayByParity(int[] nums) {
    int left = 0;
    for (int right = 0; right < nums.length; right++) {
        if (nums[right] % 2 == 0) {          // condition: even
            int temp = nums[left];
            nums[left] = nums[right];
            nums[right] = temp;
            left++;
        }
    }
    return nums;
}
```

### Variant: Sort Array By Parity II
Here you need **evens at even indices, odds at odd indices**. Use **two pointers that both move by 2**:
```java
public int[] sortArrayByParityII(int[] nums) {
    int i = 0, j = 1;                 // i -> even slots, j -> odd slots
    int n = nums.length;
    while (i < n && j < n) {
        while (i < n && nums[i] % 2 == 0) i += 2;
        while (j < n && nums[j] % 2 == 1) j += 2;
        if (i < n && j < n) {
            int temp = nums[i];
            nums[i] = nums[j];
            nums[j] = temp;
        }
    }
    return nums;
}
```

### Example: Partition Array According to Given Pivot
Simple approach (not in-place):
```java
public int[] pivotArray(int[] nums, int pivot) {
    List<Integer> less = new ArrayList<>();
    List<Integer> equal = new ArrayList<>();
    List<Integer> greater = new ArrayList<>();

    for (int x : nums) {
        if (x < pivot) less.add(x);
        else if (x == pivot) equal.add(x);
        else greater.add(x);
    }

    int[] result = new int[nums.length];
    int idx = 0;
    for (int x : less)    result[idx++] = x;
    for (int x : equal)   result[idx++] = x;
    for (int x : greater) result[idx++] = x;
    return result;
}
```

> For an in-place/stable version, see the three-region technique below.

**Pattern recognition:** Two regions = **one boundary pointer + one scanner**.

---

## 2. THREE REGIONS (Dutch National Flag)

Think: "Small / Equal / Large" — three buckets in one pass.

### The Classic Template
```
[ 0 .. low-1 ]   -> region A (e.g., 0s)
[ low .. mid-1 ] -> region B (e.g., 1s)
[ mid .. high ]  -> unknown (to be processed)
[ high+1 .. n-1 ]-> region C (e.g., 2s)
```

```java
public void dutchFlag(int[] nums) {
    int low = 0, mid = 0, high = nums.length - 1;
    while (mid <= high) {
        if (nums[mid] == 0) {                 // goes to region A
            int temp = nums[low];
            nums[low] = nums[mid];
            nums[mid] = temp;
            low++;
            mid++;
        } else if (nums[mid] == 1) {          // stays in region B
            mid++;
        } else {                              // nums[mid] == 2, goes to region C
            int temp = nums[mid];
            nums[mid] = nums[high];
            nums[high] = temp;
            high--;                           // do NOT increment mid!
        }
    }
}
```

### Why `mid` doesn't increment in the last case
When you swap with `high`, the element coming from `high` is **unprocessed** — so you must re-examine it. Hence `mid` stays.

### Sort Colors (LeetCode 75)
Exactly the template above with values 0, 1, 2.
```java
public void sortColors(int[] nums) {
    int low = 0, mid = 0, high = nums.length - 1;
    while (mid <= high) {
        if (nums[mid] == 0) {
            int temp = nums[low]; nums[low] = nums[mid]; nums[mid] = temp;
            low++; mid++;
        } else if (nums[mid] == 1) {
            mid++;
        } else {
            int temp = nums[mid]; nums[mid] = nums[high]; nums[high] = temp;
            high--;
        }
    }
}
```

### In-Place Pivot Partition (Three Regions, Stable-ish via Linked Lists)
If you truly need stable in-place partitioning with a pivot, use a two-pass counting approach:
```java
public int[] pivotArrayInPlace(int[] nums, int pivot) {
    int less = 0, equal = 0, greater = 0;
    for (int x : nums) {
        if (x < pivot) less++;
        else if (x == pivot) equal++;
        else greater++;
    }
    int[] result = new int[nums.length];
    int iLess = 0, iEqual = less, iGreater = less + equal;
    for (int x : nums) {
        if (x < pivot) result[iLess++] = x;
        else if (x == pivot) result[iEqual++] = x;
        else result[iGreater++] = x;
    }
    System.arraycopy(result, 0, nums, 0, nums.length);
    return nums;
}
```

---

## Mental Model / Cheat Sheet

| Problem type | Pointers | Loop invariant |
|---|---|---|
| 2 regions | `left` (boundary), `right` (scanner) | `[0,left)` = good, `[left,right)` = bad |
| 3 regions | `low`, `mid`, `high` | `[0,low)`=A, `[low,mid)`=B, `[mid,high]`=unknown, `(high,n)`=C |
| Parity II (alternating) | `i`, `j` stepping by 2 | even indices hold evens, odd hold odds |

---

## How to Attack Any Partitioning Problem

1. **Identify the number of regions** (2 or 3 usually).
2. **Define the invariant** — what does each pointer's left side contain?
3. **Decide the scan direction** — usually `mid`/`right` moves forward; `high` moves backward.
4. **Handle the swap carefully** — if you swap with the *unprocessed* side, don't advance the scanner.
5. **Verify stability** if required (Dutch flag is *not* stable; the 2-region swap method *is*).

---

## Common Pitfalls

- ❌ Incrementing `mid` after swapping with `high` (skips an element).
- ❌ Using `<=` vs `<` incorrectly in the while condition.
- ❌ Forgetting the boundary pointer starts the "good" region empty.
- ❌ Assuming Dutch flag is stable — it isn't. If stability is needed, use counting + overwrite or a stable merge-like pass.
- ❌ In Java, forgetting that `int[]` is passed by reference (contents mutate), but reassigning the parameter does **not** affect the caller's reference.

If you want, I can walk through any specific problem (e.g., "Partition Array According to Given Pivot" in-place/stable) step by step in Java.