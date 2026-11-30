---
notion_page_id: 3f5db6aa-17a8-81c2-9472-c4bc2f93a9e4
---
In Java, there are several ways to represent a 2D array depending on what you're trying to do.

## 1. Declare a 2D Array

```java
int[][] matrix;
```

This only declares the variable.

---

## 2. Create a 2D Array

### Fixed size

```java
int[][] matrix = new int[3][4];
```

This creates:

- 3 rows
    
- 4 columns
    

Visual representation:

```
matrix

      0   1   2   3
    +---+---+---+---+
0   | 0 | 0 | 0 | 0 |
    +---+---+---+---+
1   | 0 | 0 | 0 | 0 |
    +---+---+---+---+
2   | 0 | 0 | 0 | 0 |
    +---+---+---+---+
```

Every element is initialized to `0`.

---

## 3. Initialize with Values

```java
int[][] matrix = {
    {1, 2, 3},
    {4, 5, 6},
    {7, 8, 9}
};
```

Visual:

```
[
 [1, 2, 3],
 [4, 5, 6],
 [7, 8, 9]
]
```

---

## 4. Access Elements

```java
System.out.println(matrix[0][0]); // 1
System.out.println(matrix[1][2]); // 6
System.out.println(matrix[2][1]); // 8
```

General syntax:

```java
matrix[row][column]
```

---

## 5. Modify Elements

```java
matrix[1][1] = 100;
```

Now the matrix becomes

```
[
 [1, 2, 3],
 [4,100,6],
 [7, 8, 9]
]
```

---

## 6. Traverse a 2D Array

### Using nested loops

```java
for (int i = 0; i < matrix.length; i++) {

    for (int j = 0; j < matrix[i].length; j++) {
        System.out.print(matrix[i][j] + " ");
    }

    System.out.println();
}
```

Output

```
1 2 3
4 100 6
7 8 9
```

---

## 7. Enhanced for-loop

```java
for (int[] row : matrix) {
    for (int value : row) {
        System.out.print(value + " ");
    }
    System.out.println();
}
```

---

## 8. Jagged (Irregular) Arrays

Java's 2D arrays are actually **arrays of arrays**, so each row can have a different length.

```java
int[][] jagged = {
    {1, 2},
    {3, 4, 5},
    {6}
};
```

Visual:

```
[
 [1,2],
 [3,4,5],
 [6]
]
```

---

## 9. Internal Representation

A Java 2D array is **not** one continuous block of memory. It's an array whose elements are references to other arrays.

```
matrix
   |
   +------+
   |      |
   v      v
 +---------+      +---------+      +---------+
 |1|2|3|   | ---> |4|5|6|   | ---> |7|8|9|   |
 +---------+      +---------+      +---------+
```

So,

```java
int[][] matrix = new int[3][4];
```

is internally similar to:

```java
int[][] matrix = new int[3][];

matrix[0] = new int[4];
matrix[1] = new int[4];
matrix[2] = new int[4];
```

---

## 10. Printing a 2D Array

If you do:

```java
System.out.println(matrix);
```

you'll get something like:

```
[[I@5acf9800
```

To print the contents:

```java
System.out.println(Arrays.deepToString(matrix));
```

Output:

```text
[[1, 2, 3], [4, 5, 6], [7, 8, 9]]
```

---

### Example Program

```java
import java.util.Arrays;

public class Main {
    public static void main(String[] args) {

        int[][] matrix = {
            {1, 2, 3},
            {4, 5, 6},
            {7, 8, 9}
        };

        System.out.println(Arrays.deepToString(matrix));

        for (int i = 0; i < matrix.length; i++) {
            for (int j = 0; j < matrix[i].length; j++) {
                System.out.print(matrix[i][j] + " ");
            }
            System.out.println();
        }
    }
}
```

Output:

```
[[1, 2, 3], [4, 5, 6], [7, 8, 9]]
1 2 3
4 5 6
7 8 9
```

The key thing to remember is:

- `matrix.length` → number of **rows**
    
- `matrix[i].length` → number of **columns** in row `i`
    
- Access an element with `matrix[row][column]`