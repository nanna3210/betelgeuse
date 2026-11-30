---
notion_page_id: 3f5db6aa-17a8-81cd-bf12-d3d933d77d5d
---
Good question — this is a very common mistake in nested loop problems 👍

---

# ❗ Why it's printing MANY times

Your code:

```java
else {
    System.out.println("no indices found ");
}
```

👉 This `else` runs for **every pair that does NOT match**

---

## 🔍 What’s happening internally

Array:

```
[0, -1, 2, -3, 1]
```

Total comparisons:

```
n(n-1)/2 = 5*4/2 = 10 pairs
```

👉 For each pair:

- If match → print indices ✅
    
- If not match → print "no indices found" ❌
    

So you get output like:

```
no indices found
no indices found
the indices are : 1 3
no indices found
no indices found
...
```

---

# ✅ Fix 1: Print "not found" ONLY ONCE

Use a flag:

```java
boolean found = false;

for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {
        if (arr[i] + arr[j] == target) {
            System.out.println("indices are: " + i + " " + j);
            found = true;
        }
    }
}

if (!found) {
    System.out.println("no indices found");
}
```

---

# ✅ Fix 2: Stop after FIRST match (best for interviews)

```java
boolean found = false;

for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {
        if (arr[i] + arr[j] == target) {
            System.out.println("indices are: " + i + " " + j);
            found = true;
            break; // stop inner loop
        }
    }
    if (found) break; // stop outer loop
}

if (!found) {
    System.out.println("no indices found");
}
```

---

# ⚡ Fix 3: Clean version (no flag, early return)

```java
for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {
        if (arr[i] + arr[j] == target) {
            System.out.println("indices are: " + i + " " + j);
            return;
        }
    }
}

System.out.println("no indices found");
```

---

# 🧠 Key Concept (IMPORTANT)

👉 Never put **"not found" inside loop**

Because:

```
Loop = checking many possibilities
Result = final conclusion (outside loop)
```

---

# 🎯 Interview Answer

> The else block executes for every unsuccessful pair comparison, causing multiple prints.  
> The correct approach is to track whether a valid pair is found and print the result once after the loop.

---

# 🚀 If you want next level

I can show:

- 🔥 Optimal HashMap solution (O(n))
    
- 🔥 Two pointer approach (sorted array)
    
- 🔥 How FAANG expects you to explain this
    

Just say 👍


Yes — **this is a very important distinction** and interviewers love asking it 🔥

---

# 🧠 Core Difference: `break` vs `return`

|Keyword|What it does|
|---|---|
|`break`|Stops the **current loop only**|
|`return`|Stops the **entire method immediately**|

---

# 🔍 Your Scenario Explained

## 🟢 Case 1: Using `break`

```java
boolean found = false;

for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {

        if (arr[i] + arr[j] == target) {
            System.out.println(i + " " + j);
            break; // ❗ only exits inner loop
        }
    }
}
```

### 👉 Behavior:

- Break exits **only inner loop**
    
- Outer loop continues
    

### ✅ Result:

👉 You may still get **multiple pairs**

---

## 🔴 Case 2: Using `return`

```java
for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {

        if (arr[i] + arr[j] == target) {
            System.out.println(i + " " + j);
            return; // ❗ exits entire method
        }
    }
}
```

### 👉 Behavior:

- Entire method stops immediately
    

### ✅ Result:

👉 Only **first matching pair** is printed

---

# 🎯 Visual Flow

## With `break`

```mermaid
flowchart TD
    A[Start] --> B[Outer loop i]
    B --> C[Inner loop j]
    C --> D{Match?}
    D -- Yes --> E[Print]
    E --> F[break inner loop]
    F --> B
    D -- No --> C
```

👉 Outer loop continues → more pairs possible

---

## With `return`

```mermaid
flowchart TD
    A[Start] --> B[Outer loop i]
    B --> C[Inner loop j]
    C --> D{Match?}
    D -- Yes --> E[Print]
    E --> X[Return → End method]
    D -- No --> C
```

👉 Everything stops immediately

---

# ⚡ Why you saw different outputs

|Approach|Output|
|---|---|
|`break`|All pairs (or multiple matches)|
|`return`|Only first match|

---

# 🔥 Important Trick (Advanced)

If you want to stop **both loops using break**, you need:

```java
outer:
for (int i = 0; i < arr.length; i++) {
    for (int j = i + 1; j < arr.length; j++) {
        if (arr[i] + arr[j] == target) {
            System.out.println(i + " " + j);
            break outer; // 🔥 breaks both loops
        }
    }
}
```

---

# 🧠 Real-Life Analogy

Think like this:

- `break` = _"Stop this task, move to next task"_
    
- `return` = _"Stop everything, go home"_
    

---

# 🎯 Interview Answer (Perfect)

> `break` exits only the current loop, so outer loops may still continue and produce more results.  
> `return` exits the entire method, ensuring only the first valid result is processed.

---

# 🚀 Next Level (Highly Recommended)

I can show you:

- ✅ How this applies in **streams vs loops**
    
- ✅ Why `return` is dangerous inside lambdas
    
- ✅ Gatherer early termination (`return false` equivalent)
    

Just tell me 👍