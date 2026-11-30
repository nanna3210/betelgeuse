---
notion_page_id: 3f5db6aa-17a8-8181-bb52-f0d9e453fecc
---
To find the **minimum and maximum sum of any two numbers** in a **given array**, here's the logic:

### Example:

For array: `[4, 1, 9, 3]`

- All possible pairs of sums:
    
    - 4+1 = 5
        
    - 4+9 = 13
        
    - 4+3 = 7
        
    - 1+9 = 10
        
    - 1+3 = 4
        
    - 9+3 = 12
        
- **Minimum sum** = 4 (1+3)
    
- **Maximum sum** = 13 (4+9)
    

---

### ✅ Java Code (Traditional Way):

```java
public class MinMaxSum {
    public static void main(String[] args) {
        int[] arr = {4, 1, 9, 3};

        int minSum = Integer.MAX_VALUE;
        int maxSum = Integer.MIN_VALUE;

        for (int i = 0; i < arr.length; i++) {
            for (int j = i + 1; j < arr.length; j++) {
                int sum = arr[i] + arr[j];
                minSum = Math.min(minSum, sum);
                maxSum = Math.max(maxSum, sum);
            }
        }

        System.out.println("Minimum Sum of Any Two Numbers: " + minSum);
        System.out.println("Maximum Sum of Any Two Numbers: " + maxSum);
    }
}
```

### Output:

```
Minimum Sum of Any Two Numbers: 4
Maximum Sum of Any Two Numbers: 13
```

Would you like the **Java 8 Streams** version of this too?