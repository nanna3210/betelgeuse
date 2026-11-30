---
notion_page_id: 3f5db6aa-17a8-81f5-87b9-d409351d8cb9
---
```java
public class NannaPractice {  
    public static void main ( String[] args ) {  
       int arr[] = { 2 , 4 , 1 , 7 , 5 , 0 };  
       nextPermutation(arr);  
       System.out.println( Arrays.toString(arr));  
    }    private static void nextPermutation ( int[] nums ) {  
       int n = nums.length;  
       int index = -1;  
       for ( int i = n-2 ; i >=0  ; i-- ) {  
          if ( nums[ i ] < nums[ i + 1 ] ) {  
             index = i;  
             break;  
          }       }       if(index == -1){  
          reverseArray ( nums, 0,n-1 );  
          return;  
       }       for ( int i = n-1 ; i >=index  ; i-- ) {  
          if ( nums[i] >nums[index] ){  
             int temp = nums[ i ];  
             nums[ i ] = nums[ index ];  
             nums[ index ] = temp;  
             break;  
          }                 }  
       reverseArray ( nums, index+1, n-1 );  
          
    }  
    public static void reverseArray(int[] arr , int start, int end){  
                
while(start<end){  
          int temp = arr[start];  
          arr[ start ] = arr[ end ];  
          arr[ end ] = temp;  
          start++;  
          end--;  
       }    }    }
```

got the whole idea from striver video youtube channel take u forword 
the link is 
[Next Permutation - Intuition in Detail 🔥 | Brute to Optimal](https://www.youtube.com/watch?v=JDOXKqF60RQ)


# LeetCode 31: Next Permutation - Complete Visual Guide

## The Problem
Implement **next permutation**, which rearranges numbers into the **lexicographically next greater permutation** of numbers.

```
Input:  [1, 2, 3]
Output: [1, 3, 2]

Input:  [3, 2, 1]
Output: [1, 2, 3]  (wrap around to smallest)

Input:  [1, 1, 5]
Output: [1, 5, 1]
```

---

## Core Concept: The Pivot Method

Think of it like finding the **next number** you'd say in a dictionary order.

### The 4-Step Algorithm

```
Step 1: Find the PIVOT (rightmost element smaller than its next)
Step 2: Find the SUCCESSOR (smallest element in suffix larger than pivot)
Step 3: SWAP pivot with successor
Step 4: REVERSE the suffix (to make it ascending)
```

---

## Visual Walkthrough: [1, 2, 7, 4, 3, 1]

### Step 0: Initial Array

```
Index:  0   1   2   3   4   5
Value: [1,  2,  7,  4,  3,  1]
        ↑                   ↑
      start                end
```

---

### Step 1: Find the Pivot 🔍

**Scan from RIGHT to LEFT** - Find first element that breaks the decreasing pattern.

```
Start from end and compare with previous:

[1, 2, 7, 4, 3, 1]
              ↑  ↑
Compare: 3 < 1? → NO (3 > 1, pattern is decreasing ✓)

[1, 2, 7, 4, 3, 1]
           ↑  ↑
Compare: 4 < 3? → NO (4 > 3, decreasing ✓)

[1, 2, 7, 4, 3, 1]
        ↑  ↑
Compare: 7 < 4? → NO (7 > 4, decreasing ✓)

[1, 2, 7, 4, 3, 1]
     ↑  ↑
Compare: 2 < 7? → YES! 🎯

PIVOT FOUND at index 1 (value = 2)
```

**Visual:**
```
Array: [1,  2,  7,  4,  3,  1]
        ↑   ↑   ←←←←←←←←←←←←←←
        │   │   Suffix is DECREASING: [7, 4, 3, 1]
        │   │
        │   └─ PIVOT = 2 (first element smaller than right neighbor)
        │
        └─ Prefix (unchanged)
```

**Why this works:** The suffix `[7, 4, 3, 1]` is the **maximum arrangement** of those digits. To get the next permutation, we must change the pivot.

---

### Step 2: Find the Successor 🎯

**Find the smallest element in suffix that's GREATER than pivot (2)**

```
Suffix:    [7,  4,  3,  1]
           ↑   ↑   ↑   ↑
           │   │   │   │
           │   │   │   └─ 1 > 2? NO
           │   │   └─ 3 > 2? YES ✓ (candidate)
           │   └─ 4 > 2? YES ✓
           └─ 7 > 2? YES ✓

Smallest element > 2 is: 3 (at index 4)
```

**Visual:**
```
Array: [1,  2,  7,  4,  3,  1]
        ↑   ↑       ↑   ↑   ↑
        │   │       │   │   │
        │   │       │   │   └─ 1 (too small)
        │   │       │   └─ 3 ← SUCCESSOR! (smallest > pivot)
        │   │       └─ 4 (larger than 3)
        │   └─ PIVOT
        └─ Prefix
```

**Why find smallest greater:** We want the **next** permutation, not a far jump. So we increase the pivot by the smallest possible amount.

---

### Step 3: Swap Pivot with Successor 🔄

**Before swap:**
```
[1,  2,  7,  4,  3,  1]
     ↑           ↑
   pivot      successor
```

**After swap:**
```
[1,  3,  7,  4,  2,  1]
     ↑           ↑
   pivot      successor moved
```

**Visual:**
```
Before: [1, 2, 7, 4, 3, 1]
           └──────┘
           SWAP!
After:  [1, 3, 7, 4, 2, 1]

Notice: 2 and 3 exchanged places
```

**Why swap:** We increase the pivot value to the next possible value (3 instead of 2).

---

### Step 4: Reverse the Suffix 🔄

**Suffix is everything AFTER the pivot position**

```
Before reversal:
[1,  3,  7,  4,  2,  1]
     ↑   ←←←←←←←←←←←←←
   pivot   suffix to reverse

After reversal:
[1,  3,  1,  2,  4,  7]
     ↑   ←←←←←←←←←←←←←
   pivot   suffix now ASCENDING!
```

**Visual:**
```
Before: [1, 3, 7, 4, 2, 1]
            └───┘
            Reverse this part

After:  [1, 3, 1, 2, 4, 7]
            └───┘
            Now ASCENDING!

Final: [1, 3, 1, 2, 4, 7] ✅
```

**Why reverse:** After swapping, the suffix is still in **decreasing order**. Reversing makes it the **smallest possible arrangement** (ascending), which is exactly what we need for the "next" permutation.

---

## Complete Animation: [1, 2, 7, 4, 3, 1] → [1, 3, 1, 2, 4, 7]

```
Step 1: Find pivot
[1, 2, 7, 4, 3, 1]
    ↑
  pivot=2  suffix=[7,4,3,1] (decreasing)

Step 2: Find successor
[1, 2, 7, 4, 3, 1]
    ↑       ↑
  pivot   successor=3 (smallest > pivot)

Step 3: Swap
[1, 3, 7, 4, 2, 1]
    ↑       ↑

Step 4: Reverse suffix
[1, 3, 1, 2, 4, 7]
    ↑  ←←←←←←←←←←←
       suffix reversed to ascending

🎉 DONE! [1, 3, 1, 2, 4, 7]
```

---

## More Examples with Visuals

### Example 2: [1, 3, 2] → [2, 1, 3]

```
Step 1: Find pivot
[1, 3, 2]
    ↑  ↑
Compare 3 < 2? NO
Compare 1 < 3? YES → pivot at index 0 (value=1)
suffix=[3,2] (decreasing)

Step 2: Find successor (smallest > 1 in suffix)
[1, 3, 2]
 ↑     ↑
pivot  successor=2

Step 3: Swap
[2, 3, 1]

Step 4: Reverse suffix
[2, 1, 3] ✅

Visual:
[1, 3, 2] → [1, 3, 2] → [2, 3, 1] → [2, 1, 3]
  ↑  ↑        ↑     ↑        ↑     ↑       ↑    ↑
 pivot        successor    swap       reverse
```

---

### Example 3: [3, 2, 1] → [1, 2, 3] (Wrap around)

```
Step 1: Find pivot
[3, 2, 1]
    ↑  ↑
Compare 2 < 1? NO
Compare 3 < 2? NO
No pivot found! → This is the LAST permutation

What to do? REVERSE the ENTIRE array!

[3, 2, 1] → reverse → [1, 2, 3] ✅

Visual:
[3, 2, 1] → [3, 2, 1] → [3, 2, 1] → [1, 2, 3]
                ↑           ↑       ← reverse all →
            no pivot found   no swap needed
```

---

### Example 4: [1, 5, 8, 4, 7, 6, 5, 3, 1]

```
Step 1: Find pivot (scan right to left)
[1, 5, 8, 4, 7, 6, 5, 3, 1]
             ↑     ↑
Compare 7 < 6? NO
Compare 4 < 7? YES → pivot at index 3 (value=4)
suffix=[7,6,5,3,1] (decreasing)

Step 2: Find successor (smallest > 4 in suffix)
[1, 5, 8, 4, 7, 6, 5, 3, 1]
             ↑        ↑
           pivot   successor=5

Step 3: Swap
[1, 5, 8, 5, 7, 6, 4, 3, 1]

Step 4: Reverse suffix (after pivot)
[1, 5, 8, 5, 1, 3, 4, 6, 7] ✅
```

**Visual timeline:**
```
[1,5,8,4,7,6,5,3,1]
       ↑   ←←←←←←←←←
     pivot   suffix decreasing

After swap:
[1,5,8,5,7,6,4,3,1]
       ↑   ←←←←←←←←←
     pivot   suffix (still decreasing)

After reverse:
[1,5,8,5,1,3,4,6,7] ✅
       ↑   ←←←←←←←←←
     pivot   suffix NOW ASCENDING!
```

---

## Key Observation: The Pattern

### What Makes the Suffix Special?

```
Array: [1, 2, 7, 4, 3, 1]
             ←←←←←←←←←←←←
             This part is DECREASING

Property: The suffix is the MAXIMUM permutation
Example: [7,4,3,1] is the largest arrangement of these digits

So to get the NEXT permutation:
1. We CAN'T make the suffix larger (it's already max)
2. We MUST change the pivot
3. Then make the suffix as SMALL as possible (ascending)
```

---

## Step-by-Step with Descending Suffix

### Why Suffix is Descending

```
When scanning from right:
[1, 2, 7, 4, 3, 1]
          ↑  ↑  ↑  ↑
          │  │  │  └─ 1 is last
          │  │  └─ 3 > 1 ✓ (descending)
          │  └─ 4 > 3 ✓ (descending)
          └─ 7 > 4 ✓ (descending)

Stop when: 2 < 7 ✨ (first break in descending pattern)
Thus suffix [7,4,3,1] is guaranteed to be DESCENDING
```

---

## Code with Visual Comments

```java
public void nextPermutation(int[] nums) {
    // Step 1: Find pivot
    int pivot = -1;
    for (int i = nums.length - 2; i >= 0; i--) {
        if (nums[i] < nums[i + 1]) {
            pivot = i;
            break;
        }
    }
    // Visual: Found pivot at index 'pivot'
    //         nums[pivot] = value that needs to increase
    
    // Step 2: If no pivot, reverse everything
    if (pivot == -1) {
        reverse(nums, 0, nums.length - 1);
        return;
    }
    // Visual: No pivot means array is in descending order
    //         This is the LAST permutation → wrap around
    
    // Step 3: Find successor (smallest element in suffix > pivot)
    int successor = nums.length - 1;
    while (nums[successor] <= nums[pivot]) {
        successor--;
    }
    // Visual: Found successor at index 'successor'
    //         nums[successor] is the smallest number > nums[pivot]
    
    // Step 4: Swap pivot with successor
    swap(nums, pivot, successor);
    // Visual: nums[pivot] now increased to next possible value
    
    // Step 5: Reverse suffix (after pivot)
    reverse(nums, pivot + 1, nums.length - 1);
    // Visual: Suffix now becomes ascending (smallest arrangement)
}
```

---

## Edge Cases Visualized

### Case 1: Array with duplicates [1, 1, 5] → [1, 5, 1]

```
Step 1: Find pivot
[1, 1, 5]
    ↑  ↑
Compare 1 < 5? YES → pivot at index 1 (value=1)
suffix=[5] (decreasing)

Step 2: Find successor (element > 1 in suffix)
[1, 1, 5]
    ↑  ↑
   pivot successor=5

Step 3: Swap
[1, 5, 1]

Step 4: Reverse suffix
[1, 5, 1] ✅ (suffix length 1, unchanged)
```

### Case 2: Duplicates [2, 3, 1, 3, 3] → [2, 3, 3, 1, 3]

```
Step 1: Find pivot (strictly less than next, not <=)
[2, 3, 1, 3, 3]
       ↑  ↑
Compare 1 < 3? YES → pivot at index 2 (value=1)
suffix=[3,3] (non-increasing)

Step 2: Find successor (> pivot, not >=)
Find rightmost element > 1 in suffix
[2, 3, 1, 3, 3]
       ↑     ↑
     pivot   successor=3 (rightmost)

Step 3: Swap
[2, 3, 3, 3, 1]
          ↑

Step 4: Reverse suffix
[2, 3, 3, 1, 3] ✅

Note: We use >, not >= to handle duplicates correctly!
```

### Case 3: Single element [1] → [1]

```
Step 1: Find pivot
Loop doesn't run (nums.length - 2 = -1)
pivot = -1

Step 2: No pivot → reverse
reverse(nums, 0, 0) → no change

Result: [1] ✅
```

---

## Complexity Visual

```
Time Complexity: O(n) - Single pass for pivot + single pass for successor + reversal

[1, 2, 7, 4, 3, 1]
 ↑           ↑     ↑
 |           |     |
 1 pass      1     reverse (n/2)
 find pivot  pass

Total: ~2n operations → O(n)

Space Complexity: O(1) - Only a few variables
```

---

## Why It Works: Mathematical Proof Visual

### Lexicographic Order

```
Think of permutations as numbers in a dictionary:

[1,2,3] < [1,3,2] < [2,1,3] < [2,3,1] < [3,1,2] < [3,2,1]

[1,2,7,4,3,1] → next is [1,3,1,2,4,7]
```

### The Pivot Logic

```
For [1, 2, 7, 4, 3, 1]:

The suffix [7,4,3,1] is the maximum arrangement
To get next permutation:
1. Increase pivot from 2 → 3 (smallest possible increase)
2. Arrange suffix in ascending order → [1,2,4,7] (minimum)

Result: [1, 3, 1, 2, 4, 7]
         ↑  ←←←←←←←←←←←←←←←
    minimum           minimum
    increase          arrangement
```

---

## Common Mistakes Visual

### ❌ Mistake 1: Using `<=` when finding pivot

```java
// WRONG!
if (nums[i] <= nums[i + 1]) {  // Should be <
    pivot = i;
}

// With [1, 1, 5]:
// Using <= would find pivot at index 0 (1 <= 1)
// Correct pivot is at index 1 (1 < 5)
```

### ❌ Mistake 2: Not finding rightmost successor

```java
// WRONG!
int successor = pivot + 1;
while (nums[successor] > nums[pivot]) {
    successor++;
}
// This finds leftmost, not rightmost!

// CORRECT
int successor = nums.length - 1;
while (nums[successor] <= nums[pivot]) {
    successor--;
}
// This finds rightmost element > pivot
```

### ❌ Mistake 3: Reversing wrong range

```java
// WRONG!
reverse(nums, pivot, nums.length - 1);  // Reverses including pivot!

// CORRECT!
reverse(nums, pivot + 1, nums.length - 1);  // Reverses suffix only
```

---

## Visual Summary Table

| Step | Action | Visual | Why |
|------|--------|--------|-----|
| 1 | Find pivot | `[1, 2, 7, 4, 3, 1]`<br>`    ↑` | Rightmost element smaller than next |
| 2 | Find successor | `[1, 2, 7, 4, 3, 1]`<br>`    ↑     ↑` | Smallest element in suffix > pivot |
| 3 | Swap | `[1, 3, 7, 4, 2, 1]` | Increase pivot minimally |
| 4 | Reverse suffix | `[1, 3, 1, 2, 4, 7]` | Make suffix as small as possible |

---

## Key Takeaways 🎯

1. **Pivot** = Rightmost element that's **smaller** than its next
2. **Suffix** = Everything after pivot is **descending**
3. **Successor** = Rightmost element **greater than** pivot in suffix
4. **Reverse** = Makes suffix ascending (smallest arrangement)
5. **No pivot** = Array is descending → reverse everything

**Remember the mantra:**
> "Find pivot, find successor, swap 'em, reverse the rest!"



```java
public class Main {  
    public static void main(String[] args) {  
    //  1 2 7 4 3 1  
       int[] nums = { 1 , 2 , 7 , 4 , 3 , 1 };  
       nextPermuTation ( nums );  
       }  
       public static  void nextPermuTation(int[] nums ) {  
       //     find the pivot  
          int pivot = -1;  
          for ( int i = nums.length -2  ; i >=0  ; i-- ) {  
             if ( nums[ i ] < nums[ i + 1 ] ) {  
                pivot = i;  
                break;  
             }  
          }  
          System.out.println ("the index is : " + pivot + "  ==  the number is " +nums[pivot]);  
          if ( pivot != -1 ) {  
//           find the successor  
             for ( int i = nums.length-1 ;  i >pivot  ; i-- ) {  
                if ( nums[ i ] > nums[pivot] ) {  
                   System.out.println ("the i  is "+ nums[i] + "and the pivot is " + nums[pivot]);  
                   swap ( nums , i , pivot );  
                   break;  
                }  
             }  
          }  
          reverse ( nums , pivot + 1 , nums.length - 1 );  
          System.out.println ( Arrays.toString (nums));  
          }  
    private static void reverse ( int[] nums , int start , int end  ) {  
       while ( start < end ) {  
          swap ( nums, start, end  );  
          start++;  
          end--;  
       }    }  
    private static void swap ( int[] nums , int i , int pivot ) {  
       int temp = nums[i];  
       nums[ i ] = nums[ pivot ];  
       nums[ pivot ] = temp;  
    }  
    }
```