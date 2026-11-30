```java 
import java.util.*;

public class NannaPractice {

    public static List<int[]> allTwoSums(int[] arrayTwo) {
        List<int[]> result = new ArrayList<>();
        for (int i = 0; i < arrayTwo.length; i++) {
            for (int j = i + 1; j < arrayTwo.length; j++) {
                if (arrayTwo[i] + arrayTwo[j] == 10) {
                    result.add(new int[]{arrayTwo[i], arrayTwo[j]});
                }
            }
        }
        if (result.isEmpty()) {
            throw new IllegalArgumentException("No pairs found that sum to 10");
        }
        return result;
    }

    public static void main(String[] args) {
        int[] arrayTwo = {5, 7, 3, 1, 3};
        List<int[]> pairs = allTwoSums(arrayTwo);

        for (int[] pair : pairs) {
            System.out.println(Arrays.toString(pair));
        }
    }
}

```

```java
import java.util.Arrays;

public class NannaPractice {

    public static int[] twoSum(int[] arrayTwo) {
        for (int i = 0; i < arrayTwo.length; i++) {
            for (int j = i + 1; j < arrayTwo.length; j++) {
                if (arrayTwo[i] + arrayTwo[j] == 10) {
                    return new int[]{arrayTwo[i], arrayTwo[j]};
                }
            }
        }
        throw new IllegalArgumentException("Number does not exist");
    }

    public static void main(String[] args) {
        int[] arrayTwo = {5, 7, 3, 1, 3};
        int[] result = twoSum(arrayTwo);
        System.out.println(Arrays.toString(result));
    }
}

```

```java 
public class NannaPractice {  
  
    public static int[] twoSum(int [] arrayTwo, int target) {  
       Map < Integer, Integer > numMap = new HashMap <> ();  
          for ( int i = 0 ; i <arrayTwo.length  ; i++ ) {  
             int complement = target - arrayTwo[ i ];  
             if(numMap.containsKey ( complement )){  
                return new int[]{ numMap.get ( complement ) , i };  
             }  
             numMap.put ( arrayTwo[ i ] , i );  
       }       throw new IllegalArgumentException ( "number not present" );  
    }  
    public static void main ( String[] args ) {  
       //    int[] arrayOne = { 0 , 1 , 2 , 3 , 4 };  
       int[] arrayTwo = { 5 , 7 , 3 , 1 , 3 , 5};  
       int[] ints     = twoSum ( arrayTwo , 10 );  
       System.out.println (Arrays.toString ( ints ));  
    }  
    }
```
Let's perform a dry run of your `twoSum` method with the given input:

**Input:**
```java
int[] arrayTwo = {5, 7, 3, 1, 3, 5};
int target = 10;
```

**Dry Run:**

| Iteration (i) | Current Value (arrayTwo[i]) | Complement (target - arrayTwo[i]) | HashMap Contents (Value → Index) | Action |
|--------------|----------------------------|----------------------------------|----------------------------------|--------|
| 0 (i=0)      | 5                          | 10 - 5 = 5                       | {} (empty)                       | 5 not in map → store {5:0} |
| 1 (i=1)      | 7                          | 10 - 7 = 3                       | {5:0}                           | 3 not in map → store {5:0, 7:1} |
| 2 (i=2)      | 3                          | 10 - 3 = 7                       | {5:0, 7:1}                      | 7 is in map (at index 1) → **Return [1, 2]** |

**Execution Flow:**

1. **Initialization**: Empty HashMap created
2. **First Iteration (i=0)**:
   - Current value: 5
   - Complement: 10 - 5 = 5
   - 5 not in map → stores {5:0}

3. **Second Iteration (i=1)**:
   - Current value: 7
   - Complement: 10 - 7 = 3
   - 3 not in map → stores {5:0, 7:1}

4. **Third Iteration (i=2)**:
   - Current value: 3
   - Complement: 10 - 3 = 7
   - 7 is present in map (at index 1)
   - **Returns [1, 2]** (indices of 7 and 3 which sum to 10)

**Output:**
```
[1, 2]
```

**Verification:**
- arrayTwo[1] = 7
- arrayTwo[2] = 3
- 7 + 3 = 10 (matches target)

**Note:** The solution correctly returns the first pair of indices found that sum to the target. In this case, it stops at the third iteration without checking the remaining elements (1, 3, 5) because it already found a valid pair.

The algorithm efficiently finds the solution in O(n) time with O(n) space complexity using the HashMap to store and check complements.

Let me explain what `numMap.get(complement), i` does in your `twoSum` method:

## Breaking Down the Return Statement

```java
return new int[]{ numMap.get(complement), i };
```

This line returns a new integer array containing two indices:

1. **`numMap.get(complement)`**:
   - Looks up the complement value in the HashMap
   - Returns the index that was stored when that complement value was originally put in the map
   - This is the index of the first number in the pair

2. **`i`**:
   - The current loop index
   - This is the index of the second number in the pair

## How It Works in Context

Let's revisit the example from your dry run:

```java
int[] arrayTwo = {5, 7, 3, 1, 3, 5};
int target = 10;
```

When the solution is found at i=2 (value=3):
1. Complement = 10 - 3 = 7
2. The HashMap contains: `{5=0, 7=1}`
3. `numMap.get(7)` returns 1 (the index where 7 was stored)
4. Current index `i` is 2
5. So it returns `[1, 2]` (indices of 7 and 3)

## Why This Works

The magic of this solution comes from how we're using the HashMap:
- We store each number as we see it (key = number, value = its index)
- For each new number, we check if its complement (target - number) exists in the map
- If found, that means:
  - The complement was seen earlier in the array (hence stored in the map)
  - The current number completes the pair to reach the target

## Key Points

1. **Order Matters**: The returned indices are in `[earlier_index, current_index]` order
2. **No Duplicate Checks**: Since we store numbers as we go, we never check a pair twice
3. **One Pass Efficiency**: This approach finds the solution in a single pass through the array

This is why the hashmap solution is so efficient (O(n) time) for the two-sum problem - it cleverly trades space for time by remembering what we've seen so far.