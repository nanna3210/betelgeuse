---
notion_page_id: 3f5db6aa-17a8-814f-8111-dfe7b17cea39
---

## Pair Problems Using the **Two Pointer Technique**

The **two pointer technique** is widely used for **pair-based problems** when the **array is sorted** or can be sorted first.

### Core Idea

- One pointer starts from **left**
    
- One pointer starts from **right**
    
- Move pointers based on the **condition**
    

### Basic Pattern

```java
int left = 0;
int right = arr.length - 1;

while(left < right){
    int sum = arr[left] + arr[right];

    if(sum == target){
        // found pair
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

### Concept Diagram

```mermaid
flowchart LR
A[Sorted Array] --> B[left pointer at start]
A --> C[right pointer at end]
B --> D[Compute condition]
C --> D
D --> E{Condition satisfied}
E -->|Yes| F[Pair found]
E -->|Too small| G[left++]
E -->|Too large| H[right--]
G --> D
H --> D
```

---

# 1️⃣ Pair With Target Sum

### Problem

Find **two numbers whose sum equals target**.

### Example

```text
nums = [1,2,3,4,6]
target = 6
```

Output

```text
[2,4]
```

---

### Dry Run

```text
Array : [1,2,3,4,6]

left = 0
right = 4
```

Step 1

```
1 + 6 = 7 > 6
right--
```

Step 2

```
1 + 4 = 5 < 6
left++
```

Step 3

```
2 + 4 = 6 ✔
pair found
```

---

### Code

```java
int[] nums = {1,2,3,4,6};
int target = 6;

int left = 0;
int right = nums.length - 1;

while(left < right){

    int sum = nums[left] + nums[right];

    if(sum == target){
        System.out.println(nums[left] + " " + nums[right]);
        break;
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

# 2️⃣ Count All Pairs With Target Sum

### Example

```text
nums = [1,2,3,4,5]
target = 6
```

Pairs

```text
(1,5)
(2,4)
```

---

### Code

```java
int count = 0;

while(left < right){

    int sum = nums[left] + nums[right];

    if(sum == target){
        count++;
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

System.out.println(count);
```

---

# 3️⃣ Closest Pair Sum

Find pair whose **sum is closest to target**.

### Example

```text
nums = [1,3,5,7]
target = 10
```

Closest pair

```text
3 + 7 = 10
```

---

### Code

```java
int closest = Integer.MAX_VALUE;

while(left < right){

    int sum = nums[left] + nums[right];

    if(Math.abs(target - sum) < Math.abs(target - closest)){
        closest = sum;
    }

    if(sum < target){
        left++;
    }else{
        right--;
    }
}
```

---

# 4️⃣ Pair With Given Difference

### Example

```text
nums = [1,3,5,8,10]
diff = 2
```

Pairs

```
(1,3)
(3,5)
(8,10)
```

---

### Code

```java
int left = 0;
int right = 1;

while(right < nums.length){

    int diff = nums[right] - nums[left];

    if(diff == target){
        System.out.println(nums[left] + " " + nums[right]);
        left++;
        right++;
    }
    else if(diff < target){
        right++;
    }
    else{
        left++;
    }
}
```

---

# 5️⃣ Remove Pair Duplicates

Example

```text
[1,1,2,2,3,3]
```

Remove duplicate pairs.

### Code

```java
int left = 0;

for(int right = 1; right < nums.length; right++){

    if(nums[left] != nums[right]){
        left++;
        nums[left] = nums[right];
    }
}
```

---

# 🔑 Key Rule (Very Important)

Two pointers work best when:

|Condition|Reason|
|---|---|
|Array sorted|pointer movement becomes predictable|
|Finding pair|sum comparison possible|
|Reducing space|avoids HashMap|

---

# Most Famous Two Pointer Pair Problems

1️⃣ **Two Sum Sorted Array**  
2️⃣ **3Sum Problem**  
3️⃣ **Container With Most Water**  
4️⃣ **Trapping Rain Water**  
5️⃣ **Remove Duplicates from Sorted Array**

---

## Interview Ready Answer

> Two pointer technique is used when the array is sorted.  
> One pointer starts from the beginning and another from the end.  
> Based on the comparison condition (sum, difference, etc.), we move pointers inward.  
> This reduces time complexity from **O(n²) to O(n)** for many pair problems.

---

✅ If you'd like, I can also show the **5 fundamental two-pointer patterns** that solve **80% of interview problems** with diagrams and dry runs.