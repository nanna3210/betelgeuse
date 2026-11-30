---
notion_page_id: 3f5db6aa-17a8-81ec-9fe3-e238818d10dd
---
Nice—moving forward. Let’s build on reversal and hit a **very common interview problem**.

---

# 🟢 LEVEL 2 – Problem 2 (EASY → INTERVIEW CORE)

## 🔹 Check if a String is a Palindrome

---

## 📌 Problem Statement

A string is a palindrome if it reads the same forward and backward.

👉 Examples:

```text
"madam"   → true  
"racecar" → true  
"hello"   → false
```

---

## 🧠 Step 1: Brute Force Idea

👉 Reverse the string and compare with original.

---

## ❌ Brute Force Code

```java
public boolean isPalindrome(String str) {
    String reversed = new StringBuilder(str).reverse().toString();
    return str.equals(reversed);
}
```

---

## 🚨 Problem with this approach

- Uses extra space (O(n))
    
- Not the best possible solution
    
- Interviewer may push: _“Can you optimize?”_
    

---

## ✅ Optimized Approach (Two Pointer 🔥)

### 💡 Idea:

- Compare characters from **start and end**
    
- Move inward
    

---

## 💻 Optimized Code

```java
public boolean isPalindrome(String str) {
    int left = 0;
    int right = str.length() - 1;

    while (left < right) {
        if (str.charAt(left) != str.charAt(right)) {
            return false;
        }
        left++;
        right--;
    }
    return true;
}
```

---

## ⏱ Complexity

- Time: **O(n)**
    
- Space: **O(1)** ✅ (best)
    

---

## 🔍 Dry Run

Input: `"madam"`

```
m == m ✔
a == a ✔
d (middle) → stop
```

👉 Output: `true`

---

## 🔥 Interview Upgrade (VERY IMPORTANT)

### ❓ What if:

👉 String contains spaces, symbols, uppercase?

Example:

```text
"A man, a plan, a canal: Panama" → true
```

---

## ✅ Advanced Solution (Industry-Level)

```java
public boolean isPalindrome(String str) {
    int left = 0, right = str.length() - 1;

    while (left < right) {
        char l = str.charAt(left);
        char r = str.charAt(right);

        // skip non-alphanumeric
        if (!Character.isLetterOrDigit(l)) {
            left++;
            continue;
        }
        if (!Character.isLetterOrDigit(r)) {
            right--;
            continue;
        }

        // compare lowercase
        if (Character.toLowerCase(l) != Character.toLowerCase(r)) {
            return false;
        }

        left++;
        right--;
    }
    return true;
}
```

---

## 🧠 What You Just Learned

- Two pointer technique
    
- String normalization
    
- Real-world validation logic
    

---

## 🎯 Real-World Use Case

- Input validation APIs
    
- Data cleaning pipelines
    
- Search systems (case-insensitive matching)
    

---

## ⚠️ Common Interview Mistakes

- Ignoring uppercase/lowercase ❌
    
- Not handling special characters ❌
    
- Using extra space unnecessarily ❌
    

---

## 🔁 Variations They Ask

- Check palindrome ignoring spaces
    
- Longest palindromic substring (🔥 HARD)
    
- Palindrome partitions
    

---

# 🧪 Your Turn (Important)

👉 Try this:

```text
Input: "No lemon, no melon"
Output: true
```

---

# 🚀 Next Step

After this, we go to:

👉 **Problem 3: First Non-Repeating Character (VERY IMPORTANT 🔥)**  
This introduces **HashMap thinking**, which is heavily used in interviews.

---

Say **“next”** when you're ready 👍