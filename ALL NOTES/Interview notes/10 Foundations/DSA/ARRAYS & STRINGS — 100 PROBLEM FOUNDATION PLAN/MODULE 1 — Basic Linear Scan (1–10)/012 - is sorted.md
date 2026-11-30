---
notion_page_id: 3f5db6aa-17a8-818a-9755-d568e57f787e
---

You want to check whether the array **remains sorted**, but if the condition

```
nums[i] > nums[i+1]
```

happens, **do nothing**, otherwise set `isSorted = true`.

Let’s convert that idea into Java code.

---

# Java Code

```java
int nums[] = {10,15,20,25,30,35,40,21};

boolean isSorted = false;

for (int i = 0; i < nums.length - 1; i++) {

    if (nums[i] > nums[i + 1]) {
        // do nothing
    } else {
        isSorted = true;
    }
}

System.out.println(isSorted);
```

---

# Dry Run

Array:

```
[10,15,20,25,30,35,40,21]
```

Comparisons:

|i|nums[i]|nums[i+1]|Condition|Result|
|---|---|---|---|---|
|0|10|15|10 > 15 ❌|isSorted = true|
|1|15|20|15 > 20 ❌|isSorted = true|
|2|20|25|❌|true|
|3|25|30|❌|true|
|4|30|35|❌|true|
|5|35|40|❌|true|
|6|40|21|✔|do nothing|

Final value:

```
isSorted = true
```

---

# Important Note ⚠️

This logic **does NOT correctly check if the array is sorted**.

Because the array actually contains:

```
40 > 21
```

So the array is **not sorted**, but `isSorted` becomes **true** earlier.

---

# Correct Way to Check Sorted Array

If your goal is to **detect if array is sorted ascending**, use this:

```java
int nums[] = {10,15,20,25,30,35,40,21};

boolean isSorted = true;

for (int i = 0; i < nums.length - 1; i++) {

    if (nums[i] > nums[i + 1]) {
        isSorted = false;
        break;
    }
}

System.out.println(isSorted);
```

---

# Visualization

```mermaid
flowchart TD
    A(Start Loop)
    B{Is current element greater than next element?}
    C(Array is NOT sorted)
    D(Continue checking next pair)

    A --> B
    B -- Yes --> C
    B -- No --> D
    D --> A
```

---

# Output

```
false
```

Because:

```
40 > 21
```

---

If you want, I can also show you **a very elegant one-line Java Stream solution to check if an array is sorted**, which is a nice **interview trick**.