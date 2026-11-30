---
notion_page_id: 3f5db6aa-17a8-81fe-b6ef-f8ef591906b3
---
```java 
    int[] num = { 1 , 2 , 3 , 4 , 5 };  
    int k = 2;  
    int theK = k % num.length;  
    reverse ( num , 0 , num.length-1 );  
    reverse ( num , 0 , k - 1 );  
    reverse ( num , k , num.length - 1 );  
    System.out.println (Arrays.toString ( num ));  
}  
  
private static int[] reverse ( int[] arr , int start , int end ) {  
    while ( start < end ) {  
       int temp = arr[ start ];  
       arr[ start ] = arr[ end ];  
       arr[ end ] = temp;  
       start++;  
       end--;  
    }          
return arr;
```

# Rotate Array by **k** Positions

## Problem

Rotate the array **to the right by `k` steps**.

**Example**

```text
Input  : nums = [1,2,3,4,5,6,7], k = 3
Output : [5,6,7,1,2,3,4]
```

Explanation:

```text
Rotate 1 step → [7,1,2,3,4,5,6]
Rotate 2 step → [6,7,1,2,3,4,5]
Rotate 3 step → [5,6,7,1,2,3,4]
```

---

# 1️⃣ Approach 1 — Brute Force (Rotate One Step k Times)

## 💡 Idea

Rotate the array **one position at a time**, repeated **k times**.

### Mermaid Diagram

```mermaid
flowchart LR
A[Start Array] --> B[Store last element]
B --> C[Shift elements right]
C --> D[Put last element at index 0]
D --> E{Repeat k times}
E -->|Yes| B
E -->|No| F[Rotated Array]
```

### Java Code

```java
public static void rotate(int[] nums, int k) {

    int n = nums.length;

    for(int i = 0; i < k; i++) {

        int last = nums[n - 1];

        for(int j = n - 1; j > 0; j--) {
            nums[j] = nums[j - 1];
        }

        nums[0] = last;
    }
}
```

### Complexity

|Time|Space|
|---|---|
|O(n × k)|O(1)|

❌ Slow when **k is large**

---

# 2️⃣ Approach 2 — Using Extra Array

## 💡 Idea

Place each element at its **new rotated position**.

New index formula:

```text
newIndex = (i + k) % n
```

### Mermaid Diagram

```mermaid
flowchart LR
A[Original Array] --> B[Compute new index]
B --> C[newIndex = (i + k) mod n]
C --> D[Place element in new array]
D --> E[Final Rotated Array]
```

### Java Code

```java
public static void rotate(int[] nums, int k) {

    int n = nums.length;
    int[] result = new int[n];

    for(int i = 0; i < n; i++) {
        result[(i + k) % n] = nums[i];
    }

    System.arraycopy(result, 0, nums, 0, n);
}
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(n)|

✔ Simple  
❌ Uses extra memory

---

# 3️⃣ Approach 3 — Reversal Algorithm (Optimal)

This is the **most common interview solution**.

## 💡 Idea

Rotate array in **three reversals**.

Example:

```text
nums = [1,2,3,4,5,6,7]
k = 3
```

### Step 1

Reverse whole array

```text
7 6 5 4 3 2 1
```

### Step 2

Reverse first **k elements**

```text
5 6 7 4 3 2 1
```

### Step 3

Reverse remaining elements

```text
5 6 7 1 2 3 4
```

---

### Mermaid Diagram

```mermaid
flowchart LR
A[Original Array] --> B[Reverse Entire Array]
B --> C[Reverse First k Elements]
C --> D[Reverse Remaining Elements]
D --> E[Rotated Array]
```

---

### Java Code

```java
public static void rotate(int[] nums, int k) {

    int n = nums.length;
    k = k % n;

    reverse(nums, 0, n - 1);
    reverse(nums, 0, k - 1);
    reverse(nums, k, n - 1);
}

private static void reverse(int[] nums, int start, int end) {

    while(start < end) {
        int temp = nums[start];
        nums[start] = nums[end];
        nums[end] = temp;

        start++;
        end--;
    }
}
```

---

### Complexity

|Time|Space|
|---|---|
|O(n)|O(1)|

✔ Best solution  
✔ No extra space

---

# 4️⃣ Approach 4 — Using Java Streams (Functional Style)

```java
int[] nums = {1,2,3,4,5,6,7};
int k = 3;
int n = nums.length;

int[] result =
IntStream.range(0,n)
         .map(i -> nums[(i - k + n) % n])
         .toArray();

System.out.println(Arrays.toString(result));
```

### Complexity

|Time|Space|
|---|---|
|O(n)|O(n)|

---

# 🔎 Real World Example

Imagine a **task scheduler queue**

```text
Tasks = [T1,T2,T3,T4,T5]
```

After rotation by **k = 2**

```text
[T4,T5,T1,T2,T3]
```

Used in:

- **Round-robin scheduling**
    
- **Circular buffers**
    
- **Load balancing**
    

---

# 🎯 Interview Ready Answer

> The optimal solution is the **Reversal Algorithm**.  
> We reverse the whole array, then reverse the first `k` elements, and finally reverse the remaining elements.  
> This achieves **O(n) time complexity and O(1) space complexity**.

---

# ❓ Common & Tricky Interview Questions

### What if **k > n** ?

Always normalize:

```java
k = k % n;
```

---

### Left Rotation vs Right Rotation

Right rotation:

```text
[1,2,3,4,5]
k=2
→ [4,5,1,2,3]
```

Left rotation:

```text
[1,2,3,4,5]
k=2
→ [3,4,5,1,2]
```

---

### Follow-up question interviewers ask

> Can you rotate **without extra space?**

Correct answer → **Reversal Algorithm**

---

✅ Since you're learning **array patterns**, the next important problems after rotation are:

- **Product of Array Except Self**
    
- **Maximum Subarray (Kadane Algorithm)**
    
- **Next Permutation**
    
- **Dutch National Flag (Sort 0,1,2)**
    

These **4 appear extremely frequently in interviews**.


You're right, **Nanna 👍** — a **dry run is essential** for understanding algorithms and for interviews.  
Let’s add the **dry run** for the **Optimal Reversal Algorithm**.

---

# Rotate Array by k Positions

## Problem

```text
nums = [1,2,3,4,5,6,7]
k = 3
```

Output:

```text
[5,6,7,1,2,3,4]
```

---

# Optimal Approach — Reversal Algorithm

## 💡 Idea

1. Reverse the **entire array**
    
2. Reverse the **first k elements**
    
3. Reverse the **remaining elements**
    

---

## Mermaid Flow Diagram

```mermaid
flowchart LR
A[Original Array] --> B[Reverse Entire Array]
B --> C[Reverse First k Elements]
C --> D[Reverse Remaining Elements]
D --> E[Rotated Array]
```

---

# 🔎 Step-by-Step Dry Run

### Initial Array

```text
nums = [1,2,3,4,5,6,7]
k = 3
n = 7
```

Normalize k

```text
k = k % n = 3
```

---

# Step 1 — Reverse Entire Array

Reverse indices **0 → 6**

```text
Before
[1,2,3,4,5,6,7]

After
[7,6,5,4,3,2,1]
```

---

# Step 2 — Reverse First k Elements

Reverse **0 → 2**

```text
Before
[7,6,5,4,3,2,1]

After
[5,6,7,4,3,2,1]
```

---

# Step 3 — Reverse Remaining Elements

Reverse **3 → 6**

```text
Before
[5,6,7,4,3,2,1]

After
[5,6,7,1,2,3,4]
```

---

# Final Result

```text
[5,6,7,1,2,3,4]
```

---

# Pointer Visualization (Important for Interviews)

### Reverse Entire Array

```text
start=0 end=6

1 2 3 4 5 6 7
↑           ↑

swap
```

```text
7 2 3 4 5 6 1
  ↑       ↑
```

Continue until pointers meet.

---

# Java Code

```java
public static void rotate(int[] nums, int k) {

    int n = nums.length;
    k = k % n;

    reverse(nums, 0, n - 1);
    reverse(nums, 0, k - 1);
    reverse(nums, k, n - 1);
}

static void reverse(int[] nums, int start, int end) {

    while(start < end) {

        int temp = nums[start];
        nums[start] = nums[end];
        nums[end] = temp;

        start++;
        end--;
    }
}
```

---

# Complexity

|Type|Complexity|
|---|---|
|Time|**O(n)**|
|Space|**O(1)**|

---

# 🎯 Interview Tip

If interviewer asks:

> “Rotate array in-place without extra memory”

Say immediately:

> **Use the Reversal Algorithm (3 reversals)**.

---

# ❓ Common Follow-Up Interview Question

### Rotate Left by k

Example

```text
[1,2,3,4,5,6,7]
k = 2
```

Output

```text
[3,4,5,6,7,1,2]
```

Steps

```
Reverse first k
Reverse remaining
Reverse whole array
```

---

✅ Next I can also show you a **very important interview pattern**

# 🔥 Array Reversal Pattern

It solves many problems:

- Rotate Array
    
- Reverse Words in String
    
- Next Permutation
    
- Two Pointer Problems
    
- Palindrome Check
    

with the **same two-pointer idea**.

If you'd like, I can also show **a visual diagram of the reversal algorithm that makes it instantly understandable**.