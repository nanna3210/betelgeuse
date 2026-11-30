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
Let's walk through an example with `nums = [0, 1, 0, 3, 12]`:
1. **Initial State**: `nums = [0, 1, 0, 3, 12]`, `k = 0`
2. **First Iteration (i=0)**: `nums[0] = 0` → skip, `k` remains 0.
3. **Second Iteration (i=1)**: `nums[1] = 1` → `nums[0] = 1`, `k = 1`.
   - `nums` becomes `[1, 1, 0, 3, 12]`.
4. **Third Iteration (i=2)**: `nums[2] = 0` → skip, `k` remains 1.
5. **Fourth Iteration (i=3)**: `nums[3] = 3` → `nums[1] = 3`, `k = 2`.
   - `nums` becomes `[1, 3, 0, 3, 12]`.
6. **Fifth Iteration (i=4)**: `nums[4] = 12` → `nums[2] = 12`, `k = 3`.
   - `nums` becomes `[1, 3, 12, 3, 12]`.
7. **Filling Zeros**: From `k = 3` to `nums.length = 5`, set `nums[3] = 0`, `nums[4] = 0`.
   - Final `nums` is `[1, 3, 12, 0, 0]`.

This approach efficiently moves all zeros to the end while maintaining the order of non-zero elements, using constant extra space and operating in linear time.