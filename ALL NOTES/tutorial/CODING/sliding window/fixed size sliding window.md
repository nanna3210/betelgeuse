---
notion_page_id: 3f5db6aa-17a8-8108-a45e-f9486afd1c89
---
Since you're practicing **sliding window patterns for coding interviews**, here is a **structured problem list for Fixed Size Sliding Window** (very common in interviews).

I arranged them from **easy → medium → tricky**, so you can build intuition step-by-step.

---

# 1️⃣ Level 1 — Core Foundation Problems

These teach the **basic fixed window movement**.

### 1. Maximum Sum Subarray of Size K

- Find the **maximum sum** of a subarray of size `k`.
    
- Return sum or subarray.
    

Example

```
arr = [2,1,5,1,3,2]
k = 3
```

Output

```
9 → [5,1,3]
```

---

### 2. Average of Subarrays of Size K

```
arr = [1,3,2,6,-1,4,1,8,2]
k = 5
```

Output

```
[2.2, 2.8, 2.4, 3.6, 2.8]
```

---

### 3. Minimum Sum Subarray of Size K

```
arr = [2,1,5,1,3,2]
k = 3
```

Output

```
7 → [1,5,1]
```

---

# 2️⃣ Level 2 — Window + Condition

These problems add **extra logic inside the window**.

### 4. First Negative Number in Every Window of Size K

Example

```
arr = [12,-1,-7,8,-15,30,16,28]
k = 3
```

Output

```
[-1,-1,-7,-15,-15,0]
```

---

### 5. Count Occurrences of Anagrams

```
text = "forxxorfxdofr"
pattern = "for"
```

Output

```
3
```

Because

```
for
orf
ofr
```

---

### 6. Maximum Number of Vowels in Substring of Size K

```
s = "abciiidef"
k = 3
```

Output

```
3
```

substring:

```
iii
```

---

# 3️⃣ Level 3 — Window + Data Structures

These are **very common interview problems**.

### 7. Sliding Window Maximum

```
arr = [1,3,-1,-3,5,3,6,7]
k = 3
```

Output

```
[3,3,5,5,6,7]
```

Uses **Deque**.

Time Complexity

```
O(n)
```

---

### 8. Maximum Sum of Distinct Subarray of Size K

```
arr = [1,5,4,2,9,9,9]
k = 3
```

Output

```
15
```

subarray

```
[5,4,6]
```

Uses **HashSet or HashMap**.

---

# 4️⃣ Level 4 — Advanced Interview Problems

### 9. Subarray with Given Sum (Fixed Window)

```
arr = [1,4,20,3,10,5]
k = 3
target = 33
```

Find subarray with sum = target.

---

### 10. K Radius Subarray Averages

Leetcode problem.

```
nums = [7,4,3,9,1,8,5,2,6]
k = 3
```

---

# 5️⃣ Fixed Sliding Window Template

This template works for **90% problems**.

```java
int windowSum = 0;

for(int i = 0; i < k; i++)
    windowSum += arr[i];

for(int i = k; i < arr.length; i++){

    windowSum += arr[i];
    windowSum -= arr[i-k];

    // process window here
}
```

Core idea

```
Add next element
Remove old element
```

---

# 6️⃣ Interview Tip (Important)

Recognize **Fixed Sliding Window** by keywords:

|Keyword|Meaning|
|---|---|
|size k|fixed window|
|every k elements|fixed|
|substring of length k|fixed|
|subarray size k|fixed|

---

# 7️⃣ Recommended Practice Order

Best order to master sliding window:

```
1 Maximum Sum Subarray Size K
2 Average of Subarrays Size K
3 First Negative in Window
4 Count Anagrams
5 Maximum Vowels
6 Sliding Window Maximum
```

If you solve these **6 problems**, you understand **80% of sliding window**.

---

✅ If you want, I can also give you **the 12 most important Sliding Window interview problems** (Amazon, Google, Uber frequently ask them).