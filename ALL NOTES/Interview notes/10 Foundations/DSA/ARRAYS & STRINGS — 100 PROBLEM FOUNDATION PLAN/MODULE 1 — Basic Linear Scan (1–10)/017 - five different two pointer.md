---
notion_page_id: 3f5db6aa-17a8-813a-b7bf-d5f2817854b5
---
These **5 pointer patterns** appear in **most array / string interview problems** and also in real systems.  
Understanding the **idea behind each pattern** is more important than memorizing code.

---

# 1️⃣ Opposite Direction Pointers

_(Classic Two Pointer)_

## Idea

Two pointers start from **both ends of the array** and move toward each other.

We use the **sorted property** of the array to eliminate possibilities.

### When to use

- Sorted array
    
- Pair problems
    
- Palindrome checking
    
- Container with most water
    

---

### Visual

Array

```
[10, 15, 20, 25, 30, 35, 40]
target = 45
```

```mermaid
graph LR
A10[10] --- A15[15] --- A20[20] --- A25[25] --- A30[30] --- A35[35] --- A40[40]

L((Left))
R((Right))

L --> A10
R --> A40
```

Logic

|Condition|Move|
|---|---|
|sum < target|left++|
|sum > target|right--|
|sum == target|pair found|

---

### Code

```java
while(left < right){
    int sum = nums[left] + nums[right];

    if(sum == target){
        System.out.println(nums[left] + "," + nums[right]);
        left++;
        right--;
    }
    else if(sum < target){
        left++;
    }
    else{
        right--;
    }
}
```

---

# 2️⃣ Sliding Window (Dynamic Two Pointer)

This is **one of the most powerful patterns in algorithms**.

## Idea

Instead of scanning all subarrays:

```
O(n²)
```

we maintain a **window that expands and shrinks**.

```
[left ........ right]
```

---

### Visual

Example: find subarray sum ≤ target

```mermaid
graph LR
A1[1] --- A2[2] --- A3[3] --- A4[4] --- A5[5]

L((L))
R((R))

L --> A1
R --> A3
```

Window expands:

```
1,2,3
```

If sum becomes too large:

```
move left pointer
```

---

### Sliding Window Flow

```mermaid
flowchart TD

A[Start] --> B[Expand Right Pointer]
B --> C{Condition Valid?}

C -->|Yes| D[Update Result]

C -->|No| E[Move Left Pointer]

D --> B
E --> B
```

---

### Used In

- Longest substring without repeating characters
    
- Maximum subarray
    
- Rate limiting
    
- Stream analytics
    
- Fraud detection
    

---

# 3️⃣ Fast & Slow Pointer

## Idea

Two pointers move at **different speeds**.

```
slow → 1 step
fast → 2 steps
```

Used heavily in **linked lists**.

---

### Cycle Detection Visualization

```mermaid
graph LR
A[1] --> B[2] --> C[3] --> D[4] --> E[5] --> C

S((Slow))
F((Fast))

S --> A
F --> A
```

Eventually:

```
fast meets slow
```

which means **cycle exists**.

---

### Floyd's Algorithm

```java
while(fast != null && fast.next != null){
    slow = slow.next;
    fast = fast.next.next;

    if(slow == fast){
        return true;
    }
}
```

---

### Used In

- Linked list cycle detection
    
- Find middle element
    
- Detect duplicate numbers
    
- Polling algorithms
    

---

# 4️⃣ Partition Pointer

Used when we need to **rearrange elements**.

Example problems

- Dutch National Flag
    
- QuickSort partition
    
- Move zeros
    

---

### Example

```
[0,1,0,3,12]
```

Goal

```
move zeros to end
```

---

### Visualization

```mermaid
graph LR
A0[0] --- A1[1] --- A0b[0] --- A3[3] --- A12[12]

S((slow))
F((fast))

S --> A0
F --> A1
```

Logic

```
fast scans array
slow stores correct position
```

---

### Code

```java
int slow = 0;

for(int fast = 0; fast < nums.length; fast++){

    if(nums[fast] != 0){

        int temp = nums[slow];
        nums[slow] = nums[fast];
        nums[fast] = temp;

        slow++;
    }
}
```

---

# 5️⃣ Multi Pointer (3Sum Pattern)

This is an extension of two pointers.

Idea

```
Fix one element
Use two pointers for the rest
```

---

### Example

```
[-4,-1,-1,0,1,2]
target = 0
```

Step 1

```
fix -1
```

Then

```
two pointer on remaining array
```

---

### Visualization

```mermaid
graph LR
A-4[-4] --- A-1[-1] --- A-1b[-1] --- A0[0] --- A1[1] --- A2[2]

F((Fixed))
L((Left))
R((Right))

F --> A-1
L --> A-1b
R --> A2
```

Check

```
-1 + -1 + 2 = 0
```

---

# Summary Table

|Pattern|Idea|Used For|
|---|---|---|
|Opposite pointers|both ends moving inward|two sum, palindrome|
|Sliding window|dynamic window|subarrays|
|Fast & slow|different speeds|linked list|
|Partition pointer|rearranging elements|quicksort|
|Multi pointer|fix one + two pointers|3sum|

---

# Mental Model

When you see problems involving:

|Problem Type|Pattern|
|---|---|
|pairs in sorted array|opposite pointer|
|subarray / substring|sliding window|
|linked list cycle|fast slow|
|rearranging elements|partition|
|3 numbers sum|multi pointer|

---

# Interview Insight

Most FAANG interview array problems reduce to:

```
Two pointer
Sliding window
HashMap
Binary search
```

These **four patterns cover ~80% of problems**.

---

If you want, I can also show you something **extremely useful**:

### The **Pointer Pattern Recognition Trick**

How top engineers **recognize which pointer pattern to apply in under 5 seconds** when they see a problem.