Yes! The logic to move zeros to the right (end) of the array is very similar to the previous problem where we removed a specific value. The key idea is to use a two-pointer approach to overwrite non-zero elements to the front of the array and then fill the remaining positions with zeros.

### Approach
1. **Initialize a pointer `k`**: This pointer will keep track of the position where the next non-zero element should be placed.
2. **Iterate through the array**: For each element in the array:
   - If the element is non-zero, place it at the position indicated by `k` and increment `k`.
3. **Fill the remaining positions with zeros**: After processing all elements, all non-zero elements will be at the beginning of the array. Fill the remaining positions from `k` to the end of the array with zeros.

### Solution Code
```java
public void moveZeroes(int[] nums) {
    int k = 0; // Pointer to place the next non-zero element

    // Move all non-zero elements to the front
    for (int i = 0; i < nums.length; i++) {
        if (nums[i] != 0) {
            nums[k] = nums[i];
            k++;
        }
    }

    // Fill the remaining positions with zeros
    while (k < nums.length) {
        nums[k] = 0;
        k++;
    }
}
```

### Explanation
1. **Initialization**: We start with `k` set to 0, which will be used to place non-zero elements in their correct positions at the front of the array.
2. **First Loop (Moving Non-zero Elements)**: As we iterate through the array with index `i`, whenever we encounter a non-zero element, we place it at the position `k` and then increment `k`. This ensures that all non-zero elements are moved to the front in their original order.
3. **Second Loop (Filling Zeros)**: After the first loop, all non-zero elements are at the beginning of the array up to index `k-1`. The remaining positions from `k` to the end of the array are filled with zeros to ensure all zeros are moved to the end.

### Example
Let's dry run the `moveZeroes` algorithm step-by-step using an example input array: `nums = [0, 1, 0, 3, 12]`.
### **Initial State**
- `nums` = `[0, 1, 0, 3, 12]`
- `k = 0` (Pointer for non-zero insertion index)
### **Phase 1: Shift Non-Zero Elements**
- **`i = 0` (`nums[0] = 0`):**
    - `nums[0] != 0` is **False**.
    - No state change. `k` remains `0`.
    - `nums` state: `[0, 1, 0, 3, 12]`
- **`i = 1` (`nums[1] = 1`):**
    - `nums[1] != 0` is **True**.
    - `nums[k] = nums[1]` $\rightarrow$ `nums[0] = 1`.
    - `k` increments from `0` to `1`.
    - `nums` state: `[1, 1, 0, 3, 12]`
- **`i = 2` (`nums[2] = 0`):**
    - `nums[2] != 0` is **False**.
    - No state change. `k` remains `1`.
    - `nums` state: `[1, 1, 0, 3, 12]`
- **`i = 3` (`nums[3] = 3`):**
    - `nums[3] != 0` is **True**.
    - `nums[k] = nums[3]` $\rightarrow$ `nums[1] = 3`.
    - `k` increments from `1` to `2`.
    - `nums` state: `[1, 3, 0, 3, 12]`
- **`i = 4` (`nums[4] = 12`):**
    - `nums[4] != 0` is **True**.
    - `nums[k] = nums[4]` $\rightarrow$ `nums[2] = 12`.
    - `k` increments from `2` to `3`.
    - `nums` state: `[1, 3, 12, 3, 12]`
### **Phase 2: Fill Remaining Positions with Zeroes**
`k = 3` and `nums.length = 5`. The `while (k < nums.length)` loop begins:
- **Iteration 1 (`k = 3`):**
    - `nums[3] = 0`
    - `k` increments to `4`.
    - `nums` state: `[1, 3, 12, 0, 12]`
- **Iteration 2 (`k = 4`):**
    - `nums[4] = 0`
    - `k` increments to `5`.
    - `nums` state: `[1, 3, 12, 0, 0]`
- **Termination (`k = 5`):**
    - Condition `5 < 5` is **False**. Loop terminates.
### **Final Output**
`nums` = `[1, 3, 12, 0, 0]`
- **Time Complexity:** $\mathcal{O}(n)$ — Passes through the array elements linearly.
- **Space Complexity:** $\mathcal{O}(1)$ — In-place modifications with no additional space allocation.

# EXAMPLE
```java 
  
public class Main {  
    public static void main(String[] args) {  
       int[] arr = {5, 0, 9, 0, 2, 0, 12, 4};  
       int[] res = new int[ arr.length ];  
       int k = 0;  
       for ( int i = 0 ; i <arr.length; i++ ) {  
          if ( arr[ i ] != 0 ) {  
             res[ k ] = arr[ i ];  
             k++;  
          }  
          }  
       while ( k < arr.length ) {  
          res[ k ] = 0;  
          k++;  
       }       System.out.println ( Arrays.toString (res));  
                
         
         
         
}  
          
      
}
```