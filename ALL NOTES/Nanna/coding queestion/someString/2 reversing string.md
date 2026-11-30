---
notion_page_id: 3f5db6aa-17a8-8183-b1a9-c92f62362033
---
Perfect. We’ll go **Easy → Medium → Hard**, but with **deep understanding like an interviewer expects**, not just solving.

---

# 🟢 LEVEL 2 – Problem 1 (EASY)

## 🔹 Reverse a String

---

## 📌 Problem Statement

Given a string, reverse it.

👉 Example:

```
Input:  "nanna"
Output: "annan"
```

---

## 🧠 Step 1: Brute Force Thinking

Simple idea:

- Traverse string from **end → start**
    
- Append characters to a new string
    

---

## ❌ Brute Force Code (Bad Practice)

```java
public String reverse(String str) {
    String result = "";
    for (int i = str.length() - 1; i >= 0; i--) {
        result += str.charAt(i); // ❌ inefficient
    }
    return result;
}
```

---

## 🚨 Problem with Above Approach

- Strings are **immutable**
    
- Every `+` creates a **new object**
    
- Time Complexity becomes 👉 **O(n²)**
    

👉 Interviewer trap: _“Why is this slow?”_

---

## ✅ Optimized Approach (IMPORTANT)

Use `StringBuilder`

---

## 💡 Optimized Code

```java
public String reverse(String str) {
    StringBuilder sb = new StringBuilder(str);
    return sb.reverse().toString();
}
```

---

## ⏱ Complexity

- Time: **O(n)**
    
- Space: **O(n)**
    

---

## 🔍 Dry Run

Input: `"abc"`

```
StringBuilder = "abc"
reverse() → "cba"
```

---

## 🧠 Interview Follow-Up (VERY IMPORTANT)

### 🔥 Q1: Can you do it WITHOUT extra space?

👉 Yes (in-place using char array)

```java
public String reverse(String str) {
    char[] arr = str.toCharArray();
    
    int left = 0, right = arr.length - 1;
    
    while (left < right) {
        char temp = arr[left];
        arr[left] = arr[right];
        arr[right] = temp;
        
        left++;
        right--;
    }
    
    return new String(arr);
}
```

---

## 🧠 Concept Used: Two Pointer Technique

```
Start → ← End
Swap until middle
```

---

## ⏱ Complexity

- Time: **O(n)**
    
- Space: **O(1)** ✅ (best)
    

---

## 🎯 Real Interview Insight

If you say:

- `StringBuilder` → Good
    
- **Two pointer in-place** → 🔥 Strong candidate
    

---

## ⚠️ Common Mistakes

- Using `+=` inside loop ❌
    
- Forgetting immutability ❌
    
- Not knowing in-place approach ❌
    

---

## 🔁 Variations They Ask

- Reverse words in a sentence
    
- Reverse only vowels
    
- Reverse string recursively
    

---

# 🧪 Your Turn

👉 Try this:

```
Input: "java backend"
Output: "dnekcab avaj"
```

But:  
👉 Write BOTH:

1. StringBuilder approach
    
2. Two-pointer approach
    

---

Once you do, I’ll:

- Review your code
    
- Show hidden traps
    
- Then move to **Problem 2 (Palindrome 🔥)**