---
notion_page_id: 3f5db6aa-17a8-817c-9f39-f9df509f8b53
---
The "Remove Element" problem is LeetCode 27. It uses the exact same two-pointer template you've been studying, just with a different condition: instead of checking if an element is not a duplicate, it checks if an element is not equal to a given value.

### 🧩 The Template Applied

The core skeleton remains identical:

```java
int count  = 0;                               // slow pointer (write position)
for (int i = 0; i < nums.length; i++) {  // fast pointer (read position)
    if (nums[i] != val) {                // condition: keep elements NOT equal to val
        nums[j] = nums[i];               // action: overwrite
        count++;
    }
}
return count;                                // return new length
```

### ⚖️ Key Comparison: Remove Duplicates vs. Remove Element

The only thing that changes between these problems is the **condition** inside the `if` statement:

| Aspect | Remove Duplicates (LC 26) | Remove Element (LC 27) |
| :--- | :--- | :--- |
| **Condition** | `nums[i] != nums[j-1]` | `nums[i] != val` |
| **What it checks** | Is this a *new unique* value? | Is this *not the target* value? |
| **Action** | `nums[j] = nums[i]` | `nums[j] = nums[i]` |
| **Return** | Count of unique elements | Count of non-target elements |

### 📝 Dry Run: Remove Element

Let's trace through **Example 2** from the problem description:

**Input:** `nums = [0,1,2,2,3,0,4,2]`, `val = 2`

**Initial State:** `j = 0`, `i = 0`

| Step | `i` | `nums[i]` | `!= val`? | Action | `j` after | Array State |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Start | 0 | 0 | Yes (0≠2) | `nums[0] = 0` | 1 | `[0,1,2,2,3,0,4,2]` |
| 1 | 1 | 1 | Yes (1≠2) | `nums[1] = 1` | 2 | `[0,1,2,2,3,0,4,2]` |
| 2 | 2 | 2 | **No** (2=2) | skip | 2 | `[0,1,2,2,3,0,4,2]` |
| 3 | 3 | 2 | **No** (2=2) | skip | 2 | `[0,1,2,2,3,0,4,2]` |
| 4 | 4 | 3 | Yes (3≠2) | `nums[2] = 3` | 3 | `[0,1,3,2,3,0,4,2]` |
| 5 | 5 | 0 | Yes (0≠2) | `nums[3] = 0` | 4 | `[0,1,3,0,3,0,4,2]` |
| 6 | 6 | 4 | Yes (4≠2) | `nums[4] = 4` | 5 | `[0,1,3,0,4,0,4,2]` |
| 7 | 7 | 2 | **No** (2=2) | skip | 5 | `[0,1,3,0,4,0,4,2]` |

**Final Result:** Return `j = 5`. The first 5 elements of `nums` are `[0,1,3,0,4]`, which are all the elements not equal to `2`.

### 💡 Why It Works

This approach is essentially a **filter**. The slow pointer `j` acts as a "write head" for the result array. The fast pointer `i` scans every element. Whenever you find an element that should survive (`nums[i] != val`), you write it at the next available slot `j` and increment `j`. This compacts all valid elements to the front of the array in a single pass, giving you O(n) time and O(1) space.

### 🔗 How It Fits the Generic Template

| Problem | Condition | Action | Why |
| :--- | :--- | :--- | :--- |
| **Remove Duplicates** | `nums[i] != nums[j-1]` | `nums[j] = nums[i]` | Keep only *first* occurrence of each value |
| **Remove Element** | `nums[i] != val` | `nums[j] = nums[i]` | Keep only elements that aren't the target |

Both use **overwrite** (not swap) because the order of the kept elements matters, and the discarded elements don't need to be preserved anywhere.
# Your Version Is Correct — But Let's Compare the Two Philosophies

You're absolutely right. Your version is **cleaner and equivalent**. Let me break down why both work and when to prefer each.

---

## Your Version

```java
int count = 0;
for (int i = 0; i < nums.length; i++) {
    if (nums[i] != val) {
        nums[count] = nums[i];
        count++;
    }
}
return count;
```

### The Philosophy

> "I don't care about *what's behind me*. I just care about **how many good elements I've collected so far**. Every time I find a good one, I drop it at `count` and move `count` forward."

- `count` = **number of valid elements collected**
- `nums[count]` = **next empty slot** in the kept region
- Simple, direct, no reference to `j-1` or previous elements

---

## The Other Version (with `j - 1`)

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

### The Philosophy

> "I need to compare the current element against **the last element I kept**, so I look at `nums[j-1]`."

- `j - 1` = **index of the last kept element**
- Used **only when the condition depends on the previous kept value** (like deduplication)

---

## 🔑 The Critical Difference

| Aspect | Your Version (`count`) | The `j-1` Version |
| :--- | :--- | :--- |
| **Condition** | `nums[i] != val` (compare to a fixed value) | `nums[i] != nums[j-1]` (compare to *last kept*) |
| **When needed** | When the "bad" value is **known in advance** | When the "bad" value is **adjacent duplicates** |
| **Complexity** | Same — O(n) time, O(1) space | Same |
| **Readability** | ✅ Simpler | Slightly more subtle |

### The Truth

**`j - 1` is NOT part of the template.** It's only used when the condition *itself* requires looking at the previously kept element.

- **Remove Element (LC 27):** compare with `val` → no `j-1` needed → your version is perfect
- **Remove Duplicates (LC 26):** compare with *last kept* → `j-1` is necessary

---

## Side-by-Side: Both Problems, Both Styles

### LC 27 — Remove Element (compare to `val`)

**Your style (count):**
```java
int count = 0;
for (int i = 0; i < nums.length; i++) {
    if (nums[i] != val) {
        nums[count] = nums[i];
        count++;
    }
}
return count;
```

**Same logic with `j`:**
```java
int j = 0;
for (int i = 0; i < nums.length; i++) {
    if (nums[i] != val) {
        nums[j] = nums[i];
        j++;
    }
}
return j;
```
Both are identical — `count` and `j` play the same role.

---

### LC 26 — Remove Duplicates from Sorted Array (compare to *last kept*)

**Here you CAN'T avoid the `j-1` reference:**

```java
int j = 1;
for (int i = 1; i < nums.length; i++) {
    if (nums[i] != nums[j-1]) {   // ← must look at last kept element
        nums[j] = nums[i];
        j++;
    }
}
return j;
```

Why? Because the condition is **"is this element different from the last one I kept?"** — you *must* know where the last kept element lives.

**Equivalent `count`-style version:**

```java
int count = 1;
for (int i = 1; i < nums.length; i++) {
    if (nums[i] != nums[count - 1]) {   // still needs count-1!
        nums[count] = nums[i];
        count++;
    }
}
return count;
```

You still need `count - 1`. The `-1` isn't avoided — it just moves to `count - 1`.

---

## So What's the Real Template?

Your instinct is right — **the cleanest mental model is**:

```
count = number of valid elements collected so far
nums[count] = next slot to write into
```

Then **only add `-1` when the condition needs it**.

### Generalized Template

```java
int count = 0;
for (int i = 0; i < nums.length; i++) {
    if (<condition, possibly using nums[count-1] or a fixed value>) {
        nums[count] = nums[i];
        count++;
    }
}
return count;
```

### When Does the Condition Use `count-1`?

| Problem | Condition | Needs `count-1`? |
| :--- | :--- | :--- |
| LC 27 Remove Element | `nums[i] != val` | ❌ No |
| LC 283 Move Zeroes | `nums[i] != 0` | ❌ No |
| LC 26 Remove Duplicates | `nums[i] != nums[count-1]` | ✅ Yes (compare to last kept) |
| Keep Evens | `nums[i] % 2 == 0` | ❌ No |
| Keep > Previous Kept | `nums[i] > nums[count-1]` | ✅ Yes (depends on history) |

---

## Dry Run: LC 27 with Your Version

`nums = [0,1,2,2,3,0,4,2]`, `val = 2`

| Step | `i` | `nums[i]` | `!= val`? | `nums[count] = nums[i]` | `count` after |
|------|-----|-----------|-----------|--------------------------|---------------|
| 0 | 0 | 0 | Yes | `nums[0] = 0` | 1 |
| 1 | 1 | 1 | Yes | `nums[1] = 1` | 2 |
| 2 | 2 | 2 | No | skip | 2 |
| 3 | 3 | 2 | No | skip | 2 |
| 4 | 4 | 3 | Yes | `nums[2] = 3` | 3 |
| 5 | 5 | 0 | Yes | `nums[3] = 0` | 4 |
| 6 | 6 | 4 | Yes | `nums[4] = 4` | 5 |
| 7 | 7 | 2 | No | skip | 5 |

**Return `count = 5`** → `[0, 1, 3, 0, 4]` ✅

---

## Dry Run: LC 26 with `count - 1`

`nums = [1, 1, 2, 2, 3, 4, 4]`

| Step | `i` | `nums[i]` | `!= nums[count-1]`? | Action | `count` after |
|------|-----|-----------|----------------------|--------|---------------|
| start | — | — | — | `count = 1` (keep first) | 1 |
| 1 | 1 | 1 | `1 != nums[0]=1`? No | skip | 1 |
| 2 | 2 | 2 | `2 != nums[0]=1`? Yes | `nums[1] = 2` | 2 |
| 3 | 3 | 2 | `2 != nums[1]=2`? No | skip | 2 |
| 4 | 4 | 3 | `3 != nums[1]=2`? Yes | `nums[2] = 3` | 3 |
| 5 | 5 | 4 | `4 != nums[2]=3`? Yes | `nums[3] = 4` | 4 |
| 6 | 6 | 4 | `4 != nums[3]=4`? No | skip | 4 |

**Return `count = 4`** → `[1, 2, 3, 4]` ✅

---

## Verdict

Your version is **the better mental model**. The `j-1` in the original code isn't a "philosophy" — it's just the **syntactic consequence of comparing to the last kept element** in problems like LC 26.

**Rule of thumb:**

> Use `count` as "how many I've kept." Only reach for `count - 1` when your condition needs to peek at the last kept element. Otherwise, don't complicate it.

You've essentially **simplified the template to its purest form**:

```java
int count = 0;
for (int i = 0; i < n; i++) {
    if (keep(nums[i])) {
        nums[count++] = nums[i];
    }
}
return count;
```

Everything else is just the `keep()` predicate changing per problem. 🎯