---
notion_page_id: 3f5db6aa-17a8-8115-9989-e72339f03631
---
You are already **very close** to the correct two-pointer implementation.  
You only need to **print the numbers when the sum equals the target**.

Let's go step by step.

---

# 1. Your Array

```
nums = [10, 15, 20, 25, 30, 35, 40]
target = 45
```

Pointers

```
left  = 0
right = 6
```

---

# 2. Pointer Movement Visualization

```mermaid
graph LR
A[10] --> B[15]
B --> C[20]
C --> D[25]
D --> E[30]
E --> F[35]
F --> G[40]

L((left))
R((right))

L --> A
R --> G
```

---

# 3. Dry Run

### Step 1

```
left = 10
right = 40
sum = 50
```

50 > 45 → move **right**

---

### Step 2

```
left = 10
right = 35
sum = 45
```

✅ Found

Pair:

```
10 + 35 = 45
```

---

### Step 3

```
left = 15
right = 30
sum = 45
```

✅ Found

Pair:

```
15 + 30 = 45
```

---

### Step 4

```
left = 20
right = 25
sum = 45
```

✅ Found

Pair:

```
20 + 25 = 45
```

---

# 4. Correct Java Code (Print Numbers)

```java
public class TwoPointerExample {

    public static void main(String[] args) {

        int nums[] = {10,15,20,25,30,35,40};
        int target = 45;

        int left = 0;
        int right = nums.length - 1;

        while (left < right) {

            int sum = nums[left] + nums[right];

            if (sum == target) {

                System.out.println(nums[left] + " + " + nums[right] + " = " + target);

                left++;
                right--;

            } else if (sum < target) {

                left++;

            } else {

                right--;

            }
        }
    }
}
```

---

# 5. Output

```
10 + 35 = 45
15 + 30 = 45
20 + 25 = 45
```

---

# 6. Mermaid Logic Flow

```mermaid
flowchart TD

A(Start) --> B[Set left = 0 and right = n-1]

B --> C{left < right}

C -->|No| H(Stop)

C -->|Yes| D[Compute sum = nums_left + nums_right]

D --> E{sum equals target}

E -->|Yes| F[Print pair and move both pointers]

E -->|sum < target| G[Move left pointer]

E -->|sum > target| I[Move right pointer]

F --> C
G --> C
I --> C
```

---

# 7. Important Insight

Because the array is **sorted**, we can safely decide:

|Condition|Pointer Move|
|---|---|
|sum < target|move left|
|sum > target|move right|
|sum == target|print pair|

This is why **two pointer works in O(n)** instead of **O(n²)**.

---

If you want, I can also show you a **very important interview twist**:

### Problem

Your code **breaks if the array is NOT sorted**.

Example:

```
[30,10,40,20,35,15,25]
```

Two pointer **fails here**.

I can show you **why two pointer fails in unsorted arrays** with a **diagram that makes the concept crystal clear**.


# using hashmap 

```java
  
  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int nums[] = { 10 , 15 , 20 , 25 , 30 , 35 , 40 , 3 , -3};  
       int target = 13;  
       HashMap < Integer, Integer > hashingMap  = new HashMap <> ();  
       for ( int i = 0 ; i <nums.length ; i++ ) {  
          int complement = target - nums[i] ;  
          if ( hashingMap.containsKey ( complement ) ) {  
             System.out.println ( "found a pair " + nums[ i ] + " and " + complement );  
             }else {  
             hashingMap.put ( nums[ i ] , i );  
          }  
          }  
       }  
}
```

## it will not give all pairs 
Yes, **you are absolutely correct** 👍  
The **standard HashMap Two Sum solution does NOT return all pairs**.

It is designed for the classic interview problem:

> **Find one pair whose sum equals the target.**

---

# 1️⃣ Why HashMap Two Sum Doesn't Return All Pairs

Look at the usual logic:

```java
if(map.containsKey(complement)){
    System.out.println(num + " " + complement);
}
map.put(num, i);
```

The **moment a complement is found**, we treat it as the answer.

But this approach has two limitations:

### Problem 1 — Only previous elements are checked

The algorithm only looks **backward in the array**.

Example

```
nums = [1,2,3,4,5]
target = 6
```

Possible pairs

```
1 + 5
2 + 4
```

But depending on implementation, you may only get **one**.

---

### Problem 2 — Duplicate pairs may be skipped

Example

```
nums = [1,1,1,5,5]
target = 6
```

Pairs possible:

```
1 + 5
1 + 5
1 + 5
```

But HashMap normally gives **only one**.

---

# 2️⃣ What HashMap Two Sum Is Designed For

### Objective

```
Find ONE pair quickly
```

Time complexity

```
O(n)
```

That is why interviewers like it.

---

# 3️⃣ If You Want **All Pairs**

Two approaches exist.

---

# Approach 1 — Two Pointer (Best if array sorted)

Example

```
nums = [1,2,3,4,5]
target = 6
```

### Idea

Start from both ends.

```mermaid
flowchart LR
A[left pointer] --> B[Check sum]
C[right pointer] --> B

B --> D{sum == target}

D -->|Yes| E[record pair move both]
D -->|sum < target| F[left++]
D -->|sum > target| G[right--]
```

---

### Code

```java
Arrays.sort(nums);

int left = 0;
int right = nums.length - 1;

while(left < right){

    int sum = nums[left] + nums[right];

    if(sum == target){
        System.out.println(nums[left] + " " + nums[right]);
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

# 4️⃣ Example Dry Run

```
nums = [10,15,20,25,30,35,40,3]
target = 13
```

Sorted

```
[3,10,15,20,25,30,35,40]
```

```
left=3
right=40
sum=43 > 13
```

move right

```
left=3
right=35
```

Eventually

```
3 + 10 = 13
```

Pair found.

---

# 5️⃣ HashMap Version That Finds **All Pairs**

You must store **multiple indexes**.

```java
HashSet<Integer> seen = new HashSet<>();

for(int num : nums){

    int complement = target - num;

    if(seen.contains(complement)){
        System.out.println(num + " " + complement);
    }

    seen.add(num);
}
```

But this still doesn't handle **duplicates perfectly**.

---

# 6️⃣ True "Find All Pairs" Algorithm

For unsorted arrays:

```
Brute force
```

```java
for(int i=0;i<n;i++){
    for(int j=i+1;j<n;j++){

        if(nums[i] + nums[j] == target){
            System.out.println(nums[i]+" "+nums[j]);
        }

    }
}
```

Time

```
O(n²)
```

But it finds **every pair**.

---

# 7️⃣ Real Philosophy Behind Two Sum Algorithms

|Method|Purpose|Time|
|---|---|---|
|Brute Force|all pairs|O(n²)|
|HashMap|find one pair fast|O(n)|
|Two Pointer|all pairs in sorted array|O(n)|

---

# 8️⃣ Interview Trick Question

Interviewer might ask:

> Why doesn't HashMap Two Sum always return all pairs?

Correct answer:

> Because it stores only previously seen elements and usually overwrites duplicates. It is optimized to find a pair quickly rather than enumerate all possible pairs.

---

# 🔥 Important Insight (Senior Developer Thinking)

There are actually **3 different Two Sum problems**

1️⃣ **Find one pair** → HashMap  
2️⃣ **Find all pairs** → Two Pointer / brute force  
3️⃣ **Count number of pairs** → HashMap frequency

---

If you want, I can also show you the **5 fundamental patterns of Two Pointer problems** (this is a very powerful concept used in 80% of array interview questions).

Yes, you **can implement Two Sum using a `for-each` loop**, but there is an important limitation:

> A `for-each` loop **does not give you the index directly**.

So if the problem requires **indexes of the pair** (like the classic LeetCode Two Sum), you must **track the index manually**.

---

# 1️⃣ Two Sum Using `for-each` Loop (HashMap)

### Idea

We still use the **HashMap complement technique**:

```
target - currentNumber
```

If the complement already exists → pair found.

---

### Code

```java
import java.util.HashMap;

public class TwoSumForEach {

    public static void main(String[] args) {

        int nums[] = {10,15,20,25,30,35,40,3};
        int target = 13;

        HashMap<Integer,Integer> map = new HashMap<>();

        int index = 0;

        for(int num : nums){

            int complement = target - num;

            if(map.containsKey(complement)){
                System.out.println(
                        "Pair found : " + complement + " and " + num
                );
            }

            map.put(num, index);
            index++;
        }
    }
}
```

---

# 2️⃣ Dry Run

```
nums = [10,15,20,25,30,35,40,3]
target = 13
```

### Step 1

```
num = 10
complement = 3
map = {}
not found
store 10
```

```
map = {10:0}
```

---

### Step 2

```
num = 15
complement = -2
not found
store 15
```

```
map = {10:0,15:1}
```

---

### Last Step

```
num = 3
complement = 10
```

```
10 exists in map
```

✅ Pair found

```
3 + 10 = 13
```

---

# 3️⃣ Diagram of the Idea

```mermaid
flowchart TD
A[Start foreach loop] --> B[Take current number]
B --> C[Compute complement = target - num]
C --> D{Complement in map?}

D -->|Yes| E[Pair found]
D -->|No| F[Store number in map]

F --> G[Next number]
E --> G
```

---

# 4️⃣ Why We Need `index++`

Because

```
for(int num : nums)
```

only gives the **value**, not the **position**.

So we manually track:

```
index = 0,1,2,3...
```

---

# 5️⃣ For-each vs Normal Loop

|Loop Type|Advantage|Limitation|
|---|---|---|
|`for-each`|cleaner syntax|no index|
|`for (i=0)`|index available|slightly more verbose|

Example classic version:

```java
for(int i=0;i<nums.length;i++)
```

This is why **most Two Sum solutions use the normal for loop**.

---

# 6️⃣ Interview Insight

If interviewer asks:

> Can Two Sum be implemented with a for-each loop?

Answer:

> Yes, but since for-each does not expose the index, we must manually track it if the problem requires returning indexes.

---

# 7️⃣ Small Improvement (Avoid Duplicate Pair Printing)

You can stop once pair is found.

```java
if(map.containsKey(complement)){
    System.out.println("Pair found");
    break;
}
```

---

✅ **Summary**

Two Sum with for-each works exactly like normal HashMap Two Sum, but you must **manually track the index**.

---

If you want, I can also show you something **very interesting that senior developers notice immediately**:

### ⚡ Why the line order matters

```
check map
then insert
```

and why reversing them **breaks the algorithm** in some cases.


# two sum using stream 
```java 
import java.util.*;
import java.util.stream.*;

public class TwoSumStream {

    public static void main(String[] args) {

        int[] nums = {10,15,20,25,30,35,40,3};
        int target = 13;

        Map<Integer,Integer> map = new HashMap<>();

        OptionalInt result = IntStream.range(0, nums.length)
                .filter(i -> {

                    int complement = target - nums[i];

                    if(map.containsKey(complement)){
                        System.out.println(nums[i] + " " + complement);
                        return true;
                    }

                    map.put(nums[i], i);
                    return false;

                }).findFirst();

    }
}
```


# bruteforce 
```java
int[] num = { 2,5,7,11,15 };  
    int sum = 9;  
    for ( int i = 0 ; i <num.length  ; i++ ) {  
       for ( int j = 0 ; j <=i   ; j++ ) {  
          if ( num[ i ] + num[ j ] == sum ) {  
             System.out.println ("the number that found = " + num[i] +" and " +num[j]);  
             break;  
             }  
       }  
    }  
          
}
```