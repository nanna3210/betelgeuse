---
notion_page_id: 3f5db6aa-17a8-81e9-ab03-d909322d2051
---

```java
public class NannaPractice {  
          
private static int[] twoSum ( int[] nums , int target ) {  
       int left = 0;  
       int right = nums.length -1;  
       while(left <right){  
          int sum = nums[ left ] + nums[ right ];  
             if(sum== target){  
                return new int[]{ left , right };  
             }else if (sum <target){  
                left++;  
             }else {  
                right--;  
             }  
          }  
       throw new IllegalArgumentException ( "not found" );  
       }  
    public static void main ( String[] args ) {  
       int[] nums = {1, 2, 3, 4, 6};  
       int target = 10;  
       int[] result = twoSum(nums, target);  
       System.out.println (Arrays.toString (result  ));  
                
         
}  
          
}
```

If the array is **not sorted**, the two-pointer method won't work directly. Instead, the best approach is to use a **HashMap** to track the numbers you've seen and their indices or values.

Yes — you're absolutely right!

### ✅ The HashMap approach to Two Sum works **reliably** for **any array** (sorted or unsorted), because it doesn't depend on the order of the elements.

---

### 🔍 Why HashMap Always Works

Here's the logic:

1. For each element `num` in the array:
    
    - Compute `complement = target - num`.
        
    - Check if the complement is already in the map.
        
        - If yes: a solution is found.
            
        - If no: store `num` in the map for future reference.
            
2. This works **regardless of order**, because it just checks whether a matching complement has been seen so far.
    

---

### ✅ Example

```java
int[] nums = {3, 1, 4, 2, 6};
int target = 10;
```

- Loop 1: `3` → complement `7` → not in map → store `3`
    
- Loop 2: `1` → complement `9` → not in map → store `1`
    
- Loop 3: `4` → complement `6` → not in map → store `4`
    
- Loop 4: `2` → complement `8` → not in map → store `2`
    
- Loop 5: `6` → complement `4` → **found!** return `[6, 4]`
    

---

### ⚖️ Comparison

|Feature|Two Pointers|HashMap|
|---|---|---|
|Needs Sorted Array|✅ Yes|❌ No|
|Modifies Array|✅ Often|❌ No|
|Time Complexity|O(n)|O(n)|
|Space Complexity|O(1)|O(n)|

---

### ✅ Verdict

- Use **two-pointer** when:
    
    - The array is **already sorted**, or you are **allowed to sort it**.
        
    - You want **O(1)** extra space.
        
- Use **HashMap** when:
    
    - The array is **unsorted**.
        
    - You care about **original indices**.
        
    - You want the solution to **work generally** without sorting.
        

Let me know if you want to extend this to return all pairs or deal with duplicates.

```java
  
    private static int[] twoSum ( int[] nums , int target ) {  
       Map < Integer, Integer > mappedArray = new HashMap <> ();  
       for ( int i = 0 ; i < nums.length ; i++ ) {  
          int complement = target - nums[ i ];  
          if(mappedArray.containsKey ( complement )){  
             return new int[]{ complement , nums[ i ] };  
          }  
          mappedArray.put (   nums[ i ], i );  
       }    }  
    public static void main ( String[] args ) {  
       int[] nums = {3, 1, 4, 2, 6};  
       int target = 10;  
       int[] result = twoSum(nums, target);  
       System.out.println (Arrays.toString (result  ));  
    }  
    }
```


OTHER WISE YOU CAN USE BRUTEFORCE ALWAYS

---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

