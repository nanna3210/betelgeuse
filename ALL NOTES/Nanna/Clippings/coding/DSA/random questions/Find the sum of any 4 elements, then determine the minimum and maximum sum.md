Ah, you're referring to the **Mini-Max Sum** problem.

Given:

```text
[5, 4, 9, -1, 2]
```

Find the **sum of any 4 elements**, then determine the **minimum** and **maximum** sum.

There are 5 possible sums:

|Excluded Element|Sum of Remaining 4|
|---|--:|
|5|4 + 9 - 1 + 2 = **14**|
|4|5 + 9 - 1 + 2 = **15**|
|9|5 + 4 - 1 + 2 = **10**|
|-1|5 + 4 + 9 + 2 = **20**|
|2|5 + 4 + 9 - 1 = **17**|

So:

- **Minimum Sum = 10**
    
- **Maximum Sum = 20**
    

---

### Efficient Java Solution (O(n))

Instead of calculating each sum separately:

1. Find the **total sum**.
    
2. For each element, subtract it from the total.
    
3. Track the minimum and maximum.
    

```java
int[] arr = {5, 4, 9, -1, 2};

int total = 0;

for (int num : arr) {
    total += num;
}

int minSum = Integer.MAX_VALUE;
int maxSum = Integer.MIN_VALUE;

for (int num : arr) {
    int currentSum = total - num;

    minSum = Math.min(minSum, currentSum);
    maxSum = Math.max(maxSum, currentSum);
}

System.out.println("Min Sum = " + minSum);
System.out.println("Max Sum = " + maxSum);
```

**Output:**

```text
Min Sum = 10
Max Sum = 20
```

This is the optimal solution with:

- **Time Complexity:** `O(n)`
    
- **Space Complexity:** `O(1)`
    

This is the approach expected in coding interviews and on HackerRank for the **Mini-Max Sum** problem.