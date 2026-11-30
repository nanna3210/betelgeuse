---
notion_page_id: 3f5db6aa-17a8-8118-9452-e054916315bc
---
Absolutely! Let’s go step by step. I’ll explain the **Two Pointer Algorithm**, its **strategy**, and illustrate it with a **Mermaid diagram**.

---

## **1️⃣ What is the Two Pointer Algorithm?**

The **Two Pointer Algorithm** is a technique used in problems involving **arrays or linked lists**, where you maintain **two indices (pointers)** to iterate through the data structure to achieve efficient solutions (usually O(n) time).

---

### **Key Strategy**

1. **Initialize two pointers**
    
    - Common setups:
        
        - `left` at the start, `right` at the end
            
        - `slow` and `fast` for linked lists (tortoise and hare)
            
2. **Move pointers based on conditions**
    
    - For example, in a **sorted array**:
        
        - If `arr[left] + arr[right] < target` → move `left` forward
            
        - If `arr[left] + arr[right] > target` → move `right` backward
            
3. **Stop condition**
    
    - Usually when `left >= right` or `fast` reaches the end of a list
        
4. **Result**
    
    - Can find pairs, triplets, subarrays, or detect cycles efficiently
        

---

## **2️⃣ Example Problem**

**Problem:** Find if a sorted array has **two numbers that sum to a target**.

```python
def two_sum(arr, target):
    left = 0
    right = len(arr) - 1

    while left < right:
        total = arr[left] + arr[right]
        if total == target:
            return True
        elif total < target:
            left += 1
        else:
            right -= 1
    return False

# Example
arr = [1, 2, 4, 7, 11, 15]
target = 15
print(two_sum(arr, target))  # True (4 + 11)
```

**Why Two Pointer works here:**

- Array is sorted → we can **move pointers intelligently** instead of checking all pairs (O(n²)).
    
- Time complexity: **O(n)**
    
- Space complexity: **O(1)**
    

---

## **3️⃣ Mermaid Diagram (Flow of Two Pointer)**

```mermaid
flowchart TD
    A["Start"] --> B["Initialize left = 0, right = n-1"]
    B --> C["Check sum = arr[left] + arr[right]"]
    C -->|sum == target| D["Return True / Found"]
    C -->|sum < target| E["Move left pointer right"]
    C -->|sum > target| F["Move right pointer left"]
    E --> C
    F --> C
    D --> G["End"]
    C -->|left >= right| H["Return False / Not Found"]
```

✅ This diagram shows **how pointers move based on conditions**.

---

### **4️⃣ Common Variations**

|Use Case|Pointer Setup|
|---|---|
|Find pair sum in **sorted array**|`left` at start, `right` at end|
|Reverse a string or array in place|`left` at start, `right` at end|
|Detect cycle in **linked list**|`slow` and `fast` pointers|
|Merge two sorted arrays|`i` and `j` pointers|
|Subarray problems with **sum constraints**|Sliding window (special case of two pointers)|

---

If you want, I can also make a **color-coded diagram** showing **left and right pointer movements step by step** for the example `[1, 2, 4, 7, 11, 15]` with target `15`, so it’s **visualized dynamically**.

Do you want me to do that?