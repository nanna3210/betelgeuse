---
notion_page_id: 3f5db6aa-17a8-8189-89e9-f58b7e881f7a
---
Yes. For **Move Zeroes**, remember this **Two-Pointer template**:

### 🔥 Two-Pointer Template

```java
int j = 0;

for (int i = 0; i < nums.length; i++) {

    if (condition(nums[i])) {

        // move/copy/swap the useful element
        swap(nums, i, j);

        j++;
    }
}
```

For **Move Zeroes**:

```java
int j = 0;

for (int i = 0; i < nums.length; i++) {

    if (nums[i] != 0) {

        int temp = nums[i];
        nums[i] = nums[j];
        nums[j] = temp;

        j++;
    }
}
```

### 🧠 What the pointers mean

```
i → explorer
j → position where the next valid element belongs
```

Think:

```
[ 0  1  0  3  12 ]
     ↑
     i

j → "Where should the next non-zero go?"
```

Every time `i` finds a **valid/useful element**:

```
        i
        ↓
[ 0  1  0  3  12 ]
  ↑
  j
```

Swap:

```
[ 1  0  0  3  12 ]
  ↑
  j
```

Then:

```
j++
```

---

### ⭐ General pattern to memorize

For problems like:

- Move Zeroes
- Remove Duplicates
- Move/partition elements
- Remove a specific value
- Keep only elements satisfying a condition

Think:

```
int j = 0;

for (int i = 0; i < n; i++) {

    if (IS_VALID(nums[i])) {

        // place valid element at j
        nums[j] = nums[i];

        j++;
    }
}
```

Or, when you need to **preserve the remaining elements by swapping**:

```
int j = 0;

for (int i = 0; i < n; i++) {

    if (IS_VALID(nums[i])) {
        swap(nums, i, j);
        j++;
    }
}
```

### 💡 One sentence to remember

> **`i` looks, `j` places.**

That's the core template.