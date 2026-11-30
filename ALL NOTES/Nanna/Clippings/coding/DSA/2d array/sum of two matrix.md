---
notion_page_id: 3f5db6aa-17a8-81f3-90c5-e3b0f920de64
---
Adding two matrices in Java is straightforward. The only condition is that **both matrices must have the same number of rows and columns**.

### Formula

If

```
A =      B =

1 2      5 6
3 4      7 8
```

Then

```
C = A + B

1+5   2+6
3+7   4+8

=

6 8
10 12
```

---

## Java Program

```java
public class MatrixAddition {

    public static void main(String[] args) {

        int[][] matrix1 = {
                {1, 2},
                {3, 4}
        };

        int[][] matrix2 = {
                {5, 6},
                {7, 8}
        };

        int rows = matrix1.length;
        int cols = matrix1[0].length;

        int[][] sum = new int[rows][cols];

        // Add both matrices
        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                sum[i][j] = matrix1[i][j] + matrix2[i][j];
            }
        }

        // Print result
        System.out.println("Sum Matrix:");

        for (int i = 0; i < rows; i++) {
            for (int j = 0; j < cols; j++) {
                System.out.print(sum[i][j] + " ");
            }
            System.out.println();
        }
    }
}
```

### Output

```
Sum Matrix:
6 8
10 12
```

---

# Understanding the loops

Suppose

```java
matrix1 = {
    {1, 2},
    {3, 4}
};

matrix2 = {
    {5, 6},
    {7, 8}
};
```

### First iteration

```
i = 0
j = 0

sum[0][0] = matrix1[0][0] + matrix2[0][0]
          = 1 + 5
          = 6
```

### Second iteration

```
i = 0
j = 1

sum[0][1] = 2 + 6
          = 8
```

### Third iteration

```
i = 1
j = 0

sum[1][0] = 3 + 7
          = 10
```

### Fourth iteration

```
i = 1
j = 1

sum[1][1] = 4 + 8
          = 12
```

Final matrix:

```
6  8
10 12
```

---

# If the matrices are of different sizes

Before adding them, check:

```java
if (matrix1.length != matrix2.length ||
    matrix1[0].length != matrix2[0].length) {

    System.out.println("Matrices cannot be added.");
    return;
}
```

---

### Time Complexity

- **Time:** `O(rows × cols)` (you visit each element once)
    
- **Space:** `O(rows × cols)` if you create a new result matrix, or `O(1)` extra space if you modify one of the input matrices in place.
    

This is the standard approach commonly expected in Java interviews.