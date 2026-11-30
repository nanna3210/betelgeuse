---
notion_page_id: 3f5db6aa-17a8-81fd-a531-cef6799a3a14
---
# 009. Move zeroes to end
# Move Zeroes to End of Array

## Problem

Move all **0s to the end** while **maintaining the order of non-zero elements**.

**Example**

```text
Input  : [0,1,0,3,12]
Output : [1,3,12,0,0]
```

---

# 1️⃣ Approach 1 — Brute Force (Extra Array)

## 💡 Idea

Create a **new array** and first copy all **non-zero elements**, then fill the rest with **0**.

### Mermaid Diagram

```mermaid
flowchart LR
A[Original Array: 0 1 0 3 12] --> B[Copy Non-Zero Elements]
B --> C[1 3 12]
C --> D[Fill Remaining with Zeros]
D --> E[1 3 12 0 0]
```

### Java Code

```java
public static void moveZeroes(int[] nums) {

    int[] result = new int[nums.length];
    int index = 0;

    for(int num : nums) {
        if(num != 0) {
            result[index++] = num;
        }
    }

    while(index < nums.length) {
        result[index++] = 0;
    }

    System.arraycopy(result, 0, nums, 0, nums.length);
}
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(n)|

❌ Uses extra space.

---

# 2️⃣ Approach 2 — Two Pass In-Place

## 💡 Idea

1. First move **all non-zero numbers forward**
    
2. Then fill remaining places with **0**
    

### Mermaid Diagram

```mermaid
flowchart LR
A[Array] --> B[Move Non-Zero Forward]
B --> C[1 3 12 _ _]
C --> D[Fill Remaining with 0]
D --> E[1 3 12 0 0]
```

### Java Code

```java
public static void moveZeroes(int[] nums) {

    int index = 0;

    for(int i = 0; i < nums.length; i++) {
        if(nums[i] != 0) {
            nums[index++] = nums[i];
        }
    }

    while(index < nums.length) {
        nums[index++] = 0;
    }
}
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(1)|

✔ In-place solution

---

# 3️⃣ Approach 3 — Two Pointer (Optimal)

This is the **most common interview solution**.

## 💡 Idea

Use **two pointers**

- `i` → traverses the array
    
- `j` → position where next non-zero should go
    

### Mermaid Diagram

```mermaid
flowchart LR
A[Start] --> B[i scans array]
B --> C{Is element non zero}
C -->|Yes| D[Swap with j]
D --> E[Increase j]
C -->|No| F[Move i forward]
E --> B
F --> B
```

### Pointer Visualization

```text
Index: 0 1 2 3 4
Array: 0 1 0 3 12

j=0
i=1 → swap

1 0 0 3 12

i=3 → swap

1 3 0 0 12

i=4 → swap

1 3 12 0 0
```

### Java Code

```java
public static void moveZeroes(int[] nums) {

    int j = 0;

    for(int i = 0; i < nums.length; i++) {
        if(nums[i] != 0) {

            int temp = nums[i];
            nums[i] = nums[j];
            nums[j] = temp;

            j++;
        }
    }
}
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(1)|

✔ Best solution  
✔ Single traversal

---

# 4️⃣ Approach 4 — Using Java Streams

Since you're learning **Streams**, here's one way.

```java
int[] nums = {0,1,0,3,12};

List<Integer> nonZero =
Arrays.stream(nums)
      .filter(x -> x != 0)
      .boxed()
      .toList();

int zeroCount = nums.length - nonZero.size();

List<Integer> result =
Stream.concat(nonZero.stream(),
              Stream.generate(() -> 0).limit(zeroCount))
      .toList();

System.out.println(result);
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(n)|

---

# 🔎 Real-World Example

Imagine **log processing**.

```text
0 = failed record
non-zero = valid record
```

You want to move **failed entries to the end** while preserving valid order.

---

# 🎯 Interview Ready Answer

> The optimal solution uses the **two pointer technique**.  
> One pointer scans the array and another keeps track of the position for the next non-zero element.  
> Whenever we encounter a non-zero element, we swap it with the position pointer.  
> This runs in **O(n) time and O(1) space**.

---

# ❓ Common & Tricky Interview Questions

### What if order **doesn't matter**?

You can simply **swap zeros with the end pointer**, which may be slightly faster.

---

### What if you must **minimize swaps**?

Use **Approach 2 (Two pass)** because it reduces swaps.

---

### What if array is **very large (millions)**?

Use **two pointer in-place** to avoid extra memory.

---

✅ Since you’re learning **two pointer technique**, the next important problems in this pattern are:

1️⃣ **Remove Duplicates from Sorted Array**  
2️⃣ **Container With Most Water**  
3️⃣ **3Sum**  
4️⃣ **Trapping Rain Water**

If you want, I can show the **Two Pointer Pattern that solves 15+ interview problems** with diagrams.


```java
int[] nums = { 0,1,0,3,12};  
List < Integer > list = Arrays.stream ( nums ).filter ( x -> x != 0 ).boxed ().toList ();  
int noOfZeros = nums.length - list.size ();  
int[] array = Stream.concat ( list.stream () , Stream.generate ( ( ) -> 0 ).limit ( noOfZeros ) ).mapToInt ( Integer::intValue ).toArray ();  
System.out.println (Arrays.toString ( array ));
```