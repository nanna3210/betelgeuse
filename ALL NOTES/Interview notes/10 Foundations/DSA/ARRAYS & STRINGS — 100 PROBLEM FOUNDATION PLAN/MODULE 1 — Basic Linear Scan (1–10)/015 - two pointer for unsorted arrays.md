---
notion_page_id: 3f5db6aa-17a8-8127-a54f-de5642be3f68
---

Excellent question.  
This is actually **the most important limitation of the Two Pointer technique**.

> **Two pointers only work correctly when the array is sorted (or monotonic).**

Let's understand **WHY** with intuition, diagrams, and solutions.

---

# 1. Why Two Pointer Works for Sorted Arrays

Sorted array:

```
[10, 15, 20, 25, 30, 35, 40]
```

Target = **45**

Key property:

```
numbers increase from left → right
```

So when we compute:

```
sum = nums[left] + nums[right]
```

we can **decide which pointer to move**.

|Condition|Meaning|Move|
|---|---|---|
|sum too small|need larger number|move left|
|sum too big|need smaller number|move right|

---

### Visual

```mermaid
graph LR
A10[10] --> A15[15] --> A20[20] --> A25[25] --> A30[30] --> A35[35] --> A40[40]

L((Left))
R((Right))

L --> A10
R --> A40
```

If

```
10 + 40 = 50 > 45
```

we **know** moving right decreases the sum.

This logic works **only because the array is sorted**.

---

# 2. What Happens If Array Is NOT Sorted

Example:

```
[30, 10, 40, 20, 35, 15, 25]
```

Target = **45**

---

### Initial Pointers

```mermaid
graph LR
A30[30] --> A10[10] --> A40[40] --> A20[20] --> A35[35] --> A15[15] --> A25[25]

L((Left))
R((Right))

L --> A30
R --> A25
```

```
30 + 25 = 55
```

Too large → move right

---

### Step 2

```
30 + 15 = 45
```

Works here **by chance**.

But consider another case.

---

# 3. Where It Fails

Example:

```
[8, 1, 6, 2, 9]
target = 10
```

Valid pair:

```
8 + 2 = 10
```

---

### Pointer Start

```mermaid
graph LR
A8[8] --> A1[1] --> A6[6] --> A2[2] --> A9[9]

L((Left))
R((Right))

L --> A8
R --> A9
```

```
8 + 9 = 17
```

Algorithm says:

```
sum too big → move right
```

Now:

```
8 + 2 = 10
```

It works here — but imagine if **2 was somewhere else**.

Because numbers are **not ordered**, we **cannot safely decide which pointer to move**.

The algorithm becomes unreliable.

---

# 4. Correct Solutions for Unsorted Arrays

## Solution 1 — HashMap (Best)

Time Complexity:

```
O(n)
```

Idea:

Store numbers in a map while scanning.

### Algorithm

```
for each number x
    check if target - x exists in map
    if yes → pair found
    else store x
```

---

### Code

```java
import java.util.HashMap;

public class TwoSum {

    public static void main(String[] args) {

        int nums[] = {30,10,40,20,35,15,25};
        int target = 45;

        HashMap<Integer,Integer> map = new HashMap<>();

        for(int num : nums){

            int complement = target - num;

            if(map.containsKey(complement)){
                System.out.println(num + " + " + complement + " = " + target);
            }

            map.put(num,1);
        }
    }
}
```

---

# 5. HashMap Visualization

Example

```
nums = [30,10,40,20,35]
target = 45
```

```mermaid
flowchart LR

A[Read 30] --> B[Store 30]

B --> C[Read 10]

C --> D[Check 35 in map]

D --> E[Store 10]

E --> F[Read 40]

F --> G[Check 5 in map]

G --> H[Store 40]

H --> I[Read 20]

I --> J[Check 25 in map]

J --> K[Store 20]

K --> L[Read 35]

L --> M[Check 10 in map]

M --> N[Pair Found]
```

---

# 6. Another Option

### Sort + Two Pointer

Steps

```
1. sort array
2. use two pointer
```

Complexity

```
O(n log n)
```

Code:

```java
Arrays.sort(nums);
```

Then apply the two-pointer technique.

---

# 7. Interview Ready Answer

If interviewer asks:

**What if the array is not sorted?**

Answer:

> The two-pointer technique relies on the monotonic property of a sorted array. If the array is unsorted, pointer movement decisions become invalid because moving left or right does not guarantee increasing or decreasing values. In such cases, we typically use a HashMap for O(n) lookup or sort the array first and then apply the two-pointer approach.

---

# 8. Golden Rule

```
Sorted Array   → Two Pointer
Unsorted Array → HashMap
```

---

If you want, I can also show you something **very powerful**:

### The **5 Two Pointer Patterns**

These patterns solve **70–80% of array interview problems**:

1️⃣ Opposite Direction Pointers  
2️⃣ Sliding Window  
3️⃣ Fast & Slow Pointer  
4️⃣ Partition Pointer (Dutch Flag)  
5️⃣ Three Pointer Technique (3Sum)

Once you understand these **patterns**, most problems become easy.