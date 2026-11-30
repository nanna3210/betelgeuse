---
notion_page_id: 3f5db6aa-17a8-811d-b630-cd17084bc18b
---
# 007. Find missing number (1 to n)

The **“Find Missing Number”** problem is very common in coding interviews.

**Problem:**  
You are given an array containing **numbers from `1..n`**, but **one number is missing**.  
Find the missing number.

Example:

```
Input:  [1, 2, 4, 5]
Output: 3
```

---

# 1️⃣ Approach 1 — Sum Formula (Most Common)

### 💡 Idea

Sum of numbers from `1..n`:

[  
n(n+1)/2  
]

Then subtract the **actual array sum**.

### Mermaid Diagram

```mermaid
flowchart LR
A[Array: 1 2 4 5] --> B[Expected Sum 1..5 = 15]
A --> C[Actual Sum = 12]
B --> D[Missing = 15 - 12]
C --> D
D --> E[3]
```

### Java Code

```java
public class MissingNumber {

    public static int findMissing(int[] nums, int n) {

        int expectedSum = n * (n + 1) / 2;

        int actualSum = 0;
        for (int num : nums) {
            actualSum += num;
        }

        return expectedSum - actualSum;
    }

    public static void main(String[] args) {

        int[] nums = {1,2,4,5};

        System.out.println(findMissing(nums,5));
    }
}
```

### Complexity

|Type|Complexity|
|---|---|
|Time|O(n)|
|Space|O(1)|

---

# 2️⃣ Approach 2 — XOR Trick (Interview Favorite)

### 💡 Idea

XOR cancels equal numbers.

```
a ^ a = 0
a ^ 0 = a
```

So if we XOR:

```
1 ^ 2 ^ 3 ^ 4 ^ 5
```

and

```
1 ^ 2 ^ 4 ^ 5
```

Remaining value = **3**

### Mermaid Diagram

```mermaid
flowchart LR
A[XOR 1..5] --> B[1^2^3^4^5]
C[XOR Array] --> D[1^2^4^5]
B --> E[Cancel Same Numbers]
D --> E
E --> F[Remaining = 3]
```

### Java Code

```java
public class MissingNumberXOR {

    public static int findMissing(int[] nums, int n) {

        int xor1 = 0;
        int xor2 = 0;

        for (int i = 1; i <= n; i++) {
            xor1 ^= i;
        }

        for (int num : nums) {
            xor2 ^= num;
        }

        return xor1 ^ xor2;
    }

    public static void main(String[] args) {

        int[] nums = {1,2,4,5};

        System.out.println(findMissing(nums,5));
    }
}
```

### Complexity

|Type|Complexity|
|---|---|
|Time|O(n)|
|Space|O(1)|

---

# 3️⃣ Approach 3 — Using Streams (Since you are learning Streams)

```java
int[] nums = {1,2,4,5};
int n = 5;

int expected = ((n + 1) * (n + 2)) / 2;;

int actual = Arrays.stream(nums).sum();

System.out.println(expected - actual);
```

---

# 4️⃣ Real-World Example

Imagine **order IDs**

```
1,2,3,4,5
```

But in database you received:

```
1,2,4,5
```

You can detect **missing order = 3**.

---

# 5️⃣ Interview Ready Answer

If interviewer asks:

> Find missing number in array from 1..n

You answer:

> "We can solve it using the sum formula n(n+1)/2.  
> Subtract the array sum from expected sum to get the missing number.  
> Time complexity O(n) and space O(1).  
> Another optimal approach is XOR which avoids overflow."

---

# 6️⃣ Common & Tricky Interview Questions

### ❓ What if array starts from **0..n**

Example

```
[0,1,3]
```

Missing = **2**

Solution:

```
expected sum = n(n+1)/2
```

### ❓ What if **two numbers are missing**

Different problem — solved using

```
XOR + partition
```

or

```
Math equations
```

### ❓ What if numbers are **unsorted**

No problem — all solutions still work.

---

✅ Since you are preparing **DSA + Streams**, I can also show you:

**5 Interview Variations of Missing Number**

1️⃣ Missing number  
2️⃣ First missing positive  
3️⃣ Missing ranges  
4️⃣ Find duplicate number  
5️⃣ Set mismatch problem

These **5 problems appear in FAANG interviews**.

If you want, I can also show you the **most powerful "Cyclic Sort Pattern"** that solves **10+ missing number problems in O(n)**.