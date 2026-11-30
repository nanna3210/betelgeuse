---
notion_page_id: 3f5db6aa-17a8-81ac-87d7-c944e34dc2d9
---
## Partition Pointer (Very Important Pointer Pattern)

A **partition pointer** is used when we want to **divide an array into two parts based on a condition**.

It is heavily used in:

- QuickSort
    
- Dutch National Flag Algorithm
    

The idea is to **move elements satisfying a condition to one side of the array**.

---

# 1️⃣ Core Idea

We maintain a **partition boundary**.

```text
[ valid elements | unknown elements ]
        ^
   partition pointer
```

As we scan the array, we **expand the valid region**.

---

# 2️⃣ Simple Example

### Move all even numbers to the left

Array

```text
[3,8,5,2,9,4]
```

Goal

```text
[8,2,4 | remaining numbers]
```

---

# 3️⃣ Algorithm Idea

Two pointers:

```text
i → scans array
p → partition boundary
```

Rule:

```text
If element satisfies condition
swap with partition pointer
move partition pointer
```

---

# 4️⃣ Step-by-Step Example

Array

```text
[3,8,5,2,9,4]
```

Initial

```text
p = 0
```

---

### Step 1

```text
i = 0 → 3
```

Odd → ignore

```text
[3,8,5,2,9,4]
 ^
 i
```

---

### Step 2

```text
i = 1 → 8
```

Even → swap with partition pointer

```text
swap(8,3)
```

Result

```text
[8,3,5,2,9,4]
 p
```

Move partition pointer

```text
p = 1
```

---

### Step 3

```text
i = 2 → 5
```

Odd → ignore

---

### Step 4

```text
i = 3 → 2
```

Even → swap

```text
swap(2,3)
```

Result

```text
[8,2,5,3,9,4]
    p
```

---

### Step 5

```text
i = 5 → 4
```

Even → swap

```text
[8,2,4,3,9,5]
       p
```

---

# 5️⃣ Final Partition

```text
[8,2,4 | 3,9,5]
```

Left side = valid elements.

---

# 6️⃣ Visualization

```
Initial
[3,8,5,2,9,4]

Step1
[3,8,5,2,9,4]

Step2
[8,3,5,2,9,4]

Step3
[8,3,5,2,9,4]

Step4
[8,2,5,3,9,4]

Step5
[8,2,4,3,9,5]
```

Partition line:

```
[8,2,4 | 3,9,5]
```

---

# 7️⃣ Java Code

```java
public class PartitionExample {

    public static void partition(int[] arr){

        int p = 0;

        for(int i = 0; i < arr.length; i++){

            if(arr[i] % 2 == 0){

                int temp = arr[i];
                arr[i] = arr[p];
                arr[p] = temp;

                p++;
            }
        }

        System.out.println(Arrays.toString(arr));
    }
}
```

---

# 8️⃣ Time Complexity

|Type|Complexity|
|---|---|
|Time|O(n)|
|Space|O(1)|

---

# 9️⃣ Where Partition Pointer is Used

Very common in algorithms:

1️⃣ QuickSort partition  
2️⃣ Move zeros to end  
3️⃣ Sort colors problem  
4️⃣ Even-odd partition  
5️⃣ Remove duplicates in sorted array

---

# 🔑 Interview Explanation

> A partition pointer maintains the boundary between elements that satisfy a condition and those that don't.  
> While scanning the array, elements that meet the condition are swapped with the partition boundary, expanding the valid region.

---

✅ If you'd like, I can also show you the **5 fundamental pointer patterns used in almost every coding interview** (two pointers, fast-slow, sliding window, partition pointer, merge pointer).  
Once you understand those, **most array problems become easy to recognize.**