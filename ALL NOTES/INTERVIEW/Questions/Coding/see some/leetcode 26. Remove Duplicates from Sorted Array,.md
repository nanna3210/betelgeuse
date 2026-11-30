---
notion_page_id: 3f5db6aa-17a8-8112-b28e-c8ae31a7cf8a
---
No problem. Let's forget the code for a moment and understand **the idea visually**.

## 1. What is the problem actually asking?

Suppose we have:

```
[1, 1, 2, 2, 3]
```

Because the array is **sorted**, equal numbers are next to each other.

We want:

```
[1, 2, 3, ...]
```

We don't actually care what comes after `3`.

And we need to return:

```
3
```

because there are **3 unique numbers**.

---

# 2. Imagine `i` as a "unique-number box"

We will maintain this rule:

```
Everything from index 0 to i = unique numbers
```

Initially:

```
[1, 1, 2, 2, 3]
 ↑
 i
```

The first number `1` is automatically unique.

So:

```
unique portion
     ↓
[1 | 1, 2, 2, 3]
 ↑
 i
```

Now we need another pointer to **search for the next unique number**.

That's `j`.

```
[1 | 1, 2, 2, 3]
 ↑   ↑
 i   j
```

---

# 3. What does `j` do?

`j` simply walks through the array.

It asks:

> "Is this number different from the last unique number?"

Currently:

```
i → 1
j → 1
```

Compare:

```
nums[i] == nums[j]

1 == 1
```

Yes.

So this is a **duplicate**.

We don't do anything.

Just move `j`.

```
[1 | 1, 2, 2, 3]
     ↑
     j
```

Again:

```
i → 1
j → 1
```

Duplicate.

Move `j` again:

```
[1 | 1, 2, 2, 3]
        ↑
        j
```

Now:

```
i → 1
j → 2
```

Compare:

```
1 != 2
```

🎯 **We found a new number!**

---

# 4. What do we do when we find a new number?

Our unique portion currently is:

```
[1]
```

We want to make it:

```
[1, 2]
```

So move `i` forward:

```
[1 | 1, 2, 2, 3]
    ↑
    i
```

Then copy the number found by `j` into that position:

```
nums[i] = nums[j]
```

So:

```
[1, 2 | 2, 2, 3]
    ↑
    i
```

Now our unique portion is:

```
[1, 2]
```

---

# 5. Keep doing exactly the same thing

Move `j`:

```
[1, 2 | 2, 2, 3]
        ↑
        j
```

Compare:

```
nums[i] = 2
nums[j] = 2
```

Duplicate ❌

Move `j`:

```
[1, 2 | 2, 2, 3]
           ↑
           j
```

Still duplicate.

Move `j`:

```
[1, 2 | 2, 2, 3]
              ↑
              j
```

Still duplicate.

Move `j`:

```
[1, 2 | 2, 2, 3]
                 ↑
                 j
```

Now:

```
i → 2
j → 3
```

Different!

```
2 != 3
```

🎯 Found another unique number.

Move `i`:

```
[1, 2, 2, 2, 3]
       ↑
       i
```

Copy `3`:

```
[1, 2, 3, 2, 3]
       ↑
       i
```

Now:

```
unique portion
      ↓
[1, 2, 3]
```

Done.

---

# 6. Now look at the entire process

```
Starting:

[1, 1, 2, 2, 3]
 ↑
 i
 ↑
 j
```

`j` finds duplicate:

```
[1, 1, 2, 2, 3]
 ↑  ↑
 i  j
```

Move `j`:

```
[1, 1, 2, 2, 3]
 ↑     ↑
 i     j
```

Found `2`.

Move `i` and copy:

```
[1, 2, 2, 2, 3]
    ↑
    i
```

Continue searching.

Eventually find `3`:

```
[1, 2, 3, 2, 3]
       ↑
       i
```

Therefore:

```
[1, 2, 3]
```

There are **3 unique values**.

Return:

```
3
```

---

# 7. Now the code becomes much easier

```
public int removeDuplicates(int[] nums) {

    int i = 0;

    for (int j = 1; j < nums.length; j++) {

        if (nums[i] != nums[j]) {

            i++;

            nums[i] = nums[j];
        }
    }

    return i + 1;
}
```

Understand these **3 lines**:

```
if (nums[i] != nums[j])
```

Means:

> "Did `j` find a new number?"

If yes:

```
i++;
```

Means:

> "Make space for the new unique number."

Then:

```
nums[i] = nums[j];
```

Means:

> "Put that new unique number into the unique portion."

---

## The most important picture

Remember this:

```
                 j
                 ↓
[ 1, 1, 2, 2, 3 ]
  ↑
  i

i = last unique number
j = searching for next unique number
```

When `j` finds a different number:

```
                 j
                 ↓
[ 1, 1, 2, 2, 3 ]
  ↑
  i

      ↓

[ 1, 2, 2, 2, 3 ]
     ↑
     i
```

So think:

> **`j` searches. `i` builds the answer.**

That's the entire trick behind LeetCode 26.