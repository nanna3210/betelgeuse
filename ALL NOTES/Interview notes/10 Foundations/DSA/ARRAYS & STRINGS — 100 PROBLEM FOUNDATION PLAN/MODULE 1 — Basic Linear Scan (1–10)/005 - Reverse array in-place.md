---
notion_page_id: 3f5db6aa-17a8-8164-b37d-d7234cd4641b
---
# 005. Reverse array in-place

## Summary
Reverse an array without extra space using two pointers.

## Pattern
Two pointers.

## Approach
Swap elements from both ends moving toward the center.

## Step-by-Step
1. Set `l = 0`, `r = n-1`.
2. Swap `arr[l]` and `arr[r]`.
3. Move `l++`, `r--` until they meet.

## Example
Input: `[1, 2, 3, 4]`
Output: `[4, 3, 2, 1]`

## Code Skeleton (Java)
```java
void reverse(int[] arr) {
    int l = 0, r = arr.length - 1;
    while (l < r) {
        int tmp = arr[l];
        arr[l] = arr[r];
        arr[r] = tmp;
        l++; r--;
    }
}
```

## Complexity
- Time: O(n)
- Space: O(1)

## Diagram
```mermaid
flowchart LR
  A[Left] <-->|swap| B[Right]
  B --> C[Move inward]
```

# using stream 


```java
	  
public class NannaTest {  
    public static void main ( String[] args ) {  
       int nums[] = { 10 , 15 , 20 , 25 , 30 , 35 , 40 , 3 , -3};  
       LinkedList < Integer > collect = Arrays.stream ( nums ).boxed ().collect ( Collectors.toCollection ( LinkedList::new ) );  
       Collections.reverse ( collect );  
       System.out.println (collect);  
    }  
}
```

# wrong approch 
```java 
while (left < right) {

    nums[left] = nums[right];

    left++;
    right--;
}
```
### What happens here?

You are **copying values**, not swapping.

## Dry Run

Initial array

[10,15,20,25,30,35,40,3,-3]


### Step 1

left = 0  
right = 8

nums[0] = nums[8]
Array becomes

[-3,15,20,25,30,35,40,3,-3]

⚠️ **10 is lost forever**
### Step 2

left = 1  
right = 7

nums[1] = nums[7]

Array

[-3,3,20,25,30,35,40,3,-3]

⚠️ **15 lost**

### Step 3

nums[2] = nums[6]
# another approch 
```java
for (int i = 0; i < nums.length / 2; i++) {

    int temp = nums[i];
    nums[i] = nums[nums.length - 1 - i];
    nums[nums.length - 1 - i] = temp;
}
```



---

# 1️⃣ The Idea Behind `nums[n-1-i]`

For reversing an array, each element must go to its **mirror position**.

If `n = length`

|Index|Mirror Index|
|---|---|
|0|n-1|
|1|n-2|
|2|n-3|
|i|n-1-i|

So the mirror formula is

```
mirror = n - 1 - i
```

Example

```
[10,15,20,25,30]
```

```
0 ↔ 4
1 ↔ 3
```

---

# 2️⃣ Correct Way Using That Formula

You still **must swap**, not copy.

```java
for (int i = 0; i < nums.length / 2; i++) {

    int temp = nums[i];
    nums[i] = nums[nums.length - 1 - i];
    nums[nums.length - 1 - i] = temp;
}
```

---

# 3️⃣ Dry Run

Array

```
[10,15,20,25,30]
```

### Iteration 1

```
i = 0
mirror = 4
```

Swap

```
10 ↔ 30
```

Array

```
[30,15,20,25,10]
```

---

### Iteration 2

```
i = 1
mirror = 3
```

Swap

```
15 ↔ 25
```

Array

```
[30,25,20,15,10]
```

Done.

---

# 4️⃣ Diagram of Mirror Index

```mermaid
flowchart LR
A[0] --- E[n-1]
B[1] --- D[n-2]
C[2] --- C[2]
```

Each index swaps with its **mirror partner**.

---

# 5️⃣ What Happens If You Do Only

```java
nums[i] = nums[nums.length - 1 - i];
```

Example

```
[10,15,20,25,30]
```

### i = 0

```
nums[0] = nums[4]
```

Array becomes

```
[30,15,20,25,30]
```

⚠️ `10` is lost forever.

---

### i = 1

```
nums[1] = nums[3]
```

Array

```
[30,25,20,25,30]
```

Now many values are duplicated.

Final result becomes

```
[30,25,20,25,30]
```

❌ Not reversed  
❌ Data corrupted

---

# 6️⃣ Philosophy

Reversing requires **two-way exchange**.

```
A ↔ B
```

But your line performs **one-way copy**.

```
B → A
```

So original data disappears.

---

# 7️⃣ Two Common Reverse Implementations

### Method 1 — Two Pointer

```java
while(left < right)
```

### Method 2 — Mirror Index

```java
for(i < n/2)
```

Both do the same thing.

---

# 8️⃣ Comparison

|Method|Idea|
|---|---|
|Two pointer|move from ends|
|Mirror index|compute partner index|

Both are **O(n)**.

---

# 9️⃣ Interview Answer

If interviewer asks:

> Why do we run the loop only until `n/2`?

Answer:

Because every swap fixes **two positions**, so after half the array the rest is already reversed.

---

✅ **Key Concept**

```
mirror index = n - 1 - i
```

is one of the **most important formulas in array problems**.

---

If you want, I can also show you something **very interesting most developers don't notice**:

### 🔥 The **mathematical symmetry behind arrays**

Why **`n-1-i` appears in many problems like**

- reversing arrays
    
- rotating arrays
    
- palindrome checks
    
- matrix rotation
    
- two-pointer algorithms.


# using stream 
Yes Nanna — your code is **valid and will correctly reverse the numbers**, but it works **very differently from the in-place array reversal** you wrote earlier. Let's break down what actually happens.

---

# 1️⃣ Your Code

```java
int nums[] = {10,15,20,25,30,35,40,3,-3};

LinkedList<Integer> collect =
        Arrays.stream(nums)
              .boxed()
              .collect(Collectors.toCollection(LinkedList::new));

Collections.reverse(collect);

System.out.println(collect);
```

Output

```
[-3, 3, 40, 35, 30, 25, 20, 15, 10]
```

✔ Correct reversed order.

---

# 2️⃣ Step-by-Step What Happens

### Step 1 — Create a Stream

```java
Arrays.stream(nums)
```

Creates a **primitive stream**

```
IntStream
```

Diagram

```
nums array
   ↓
IntStream
```

---

### Step 2 — Convert primitive `int` → `Integer`

```java
.boxed()
```

Because **collections cannot store primitives**.

So

```
IntStream → Stream<Integer>
```

---

### Step 3 — Collect into LinkedList

```java
.collect(Collectors.toCollection(LinkedList::new))
```

Now we build

```
LinkedList<Integer>
```

So the data becomes

```
[10,15,20,25,30,35,40,3,-3]
```

---

### Step 4 — Reverse the List

```java
Collections.reverse(collect)
```

Java swaps elements internally.

Result

```
[-3,3,40,35,30,25,20,15,10]
```

---

# 3️⃣ Visual Flow

```mermaid
flowchart LR
A[int array] --> B[IntStream]
B --> C[boxed Stream<Integer>]
C --> D[LinkedList]
D --> E[Collections.reverse]
E --> F[Reversed List]
```

---

# 4️⃣ Important Difference from Your Earlier Code

Your previous algorithm reversed **inside the same array**.

```
Memory used: O(1)
```

Your new solution creates **new data structures**.

```
Array → Stream → LinkedList
```

Memory

```
O(n)
```

---

# 5️⃣ Complexity Comparison

|Approach|Time|Space|
|---|---|---|
|Two pointer reverse|O(n)|O(1)|
|Stream + LinkedList|O(n)|O(n)|

So your version is **less memory efficient**.

---

# 6️⃣ Why `LinkedList` Is Not Even Needed

You could simply write:

```java
List<Integer> list =
        Arrays.stream(nums)
              .boxed()
              .collect(Collectors.toList());

Collections.reverse(list);
```

Same result.

---



---

# 8️⃣ Interview Insight

If asked:

> Which approach is better?

Correct answer:

**Two-pointer reverse**

Because

```
O(1) space
in-place
faster
```

Stream version is **more functional style but less efficient**.

---

# 9️⃣ When Stream Approach Makes Sense

Streams are good when you want to do **multiple transformations**.

Example:

```
filter
map
sort
collect
```

But for **simple reversing**, classic algorithms are better.

---

✅ **Conclusion**

Your code is **correct**, but it:

- creates extra objects
    
- uses more memory
    
- is slower than in-place reversal
    

---

💡 Since you're exploring streams and arrays deeply, the **next concept that will really level up your Java thinking** is:

### **How Streams internally execute pipelines (lazy evaluation)**

Most developers **misunderstand how streams actually run**. That concept is extremely useful for interviews and writing efficient code.

```java
    public static void main(String[] args) {  
       int[] arr = { 0 , 2 , 45 , 3 };  
       int[] reverseArray = reverseTheArray ( arr );  
       System.out.println (Arrays.toString ( reverseArray ));  
    }  
    private static int[] reverseTheArray ( int[] arr ) {  
       return IntStream.range ( 0 , arr.length ).map ( x -> arr.length - x - 1 ).map ( x -> arr[ x ] ).toArray ();  
       }  

```

```java 
int[] arr = { 0 , 2 , 45 , 3 };  
List < Integer > list = Arrays.stream ( arr ).boxed ().collect( Collectors.toList ());  
Collections.reverse ( list );  
System.out.println (list);
```

# note
| Method                | Type        |
| --------------------- | ----------- |
| `.toList()`           | ❌ Immutable |
| `Collectors.toList()` | ✅ Mutable   |
# naive approach 
```java 
      
    public static void main(String[] args) {  
       int[] arr = { 0 , 2 , 45 , 3 };  
       int [] reversedAArray = reverseTheArray ( arr );  
       System.out.println (Arrays.toString ( reversedAArray ));  
                
}  
    private static int[] reverseTheArray ( int[] arr ) {  
       for ( int i = 0 ; i <arr.length -1   ; i++ ) {  
          arr[ i ] = arr[ arr.length - 1 - i ];  
       }       return arr;  
    }  
}
```


# using two pointer 

```java 
public static void main(String[] args) {  
    int[] arr = { 0 , 2 , 45 , 3 };  
    int [] reversedAArray = reverseTheArray ( arr );  
    System.out.println (Arrays.toString ( reversedAArray ));  
          
}  
  
private static int[] reverseTheArray ( int[] arr ) {  
    int left = 0;  
    int right = arr.length - 1;  
    while ( left < right ) {  
       int temp = arr[ left ];  
       arr[ left ] = arr[ right ];  
       arr[ right ] = temp;  
       left++;  
       right--;  
    }    return arr;  
          
}
```