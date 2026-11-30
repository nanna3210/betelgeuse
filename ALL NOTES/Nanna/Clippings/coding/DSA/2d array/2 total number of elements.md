---
notion_page_id: 3f5db6aa-17a8-81f5-aa8d-c1c84be30782
---
To count the **total number of elements** in a 2D array, there are two common cases.

## Case 1: Regular (Rectangular) 2D Array

If every row has the same number of columns:

```java
int[][] matrix = {
    {1, 2, 3},
    {4, 5, 6},
    {7, 8, 9}
};
```

You can calculate the total elements as:

```java
int totalElements = matrix.length * matrix[0].length;

System.out.println(totalElements); // 9
```

Here:

- `matrix.length` = **3** (rows)
    
- `matrix[0].length` = **3** (columns)
    

So:

```
3 × 3 = 9
```

---

## Case 2: Jagged (Irregular) 2D Array

Suppose the rows have different lengths:

```java
int[][] matrix = {
    {1, 2},
    {3, 4, 5},
    {6}
};
```

Here, you **cannot** multiply rows by columns because each row has a different number of columns.

Instead:

```java
int count = 0;

for (int i = 0; i < matrix.length; i++) {
    count += matrix[i].length;
}

System.out.println(count); // 6
```

Or using the enhanced for loop:

```java
int count = 0;

for (int[] row : matrix) {
    count += row.length;
}

System.out.println(count); // 6
```

---

## Visual Example

```
[
 [1,2],        -> 2 elements
 [3,4,5],      -> 3 elements
 [6]           -> 1 element
]

Total = 2 + 3 + 1 = 6
```

---

## Summary

|Array Type|Formula|
|---|---|
|Regular (same columns in every row)|`matrix.length * matrix[0].length`|
|Jagged (different row lengths)|Sum of `matrix[i].length` for every row|

The second approach (summing each row's length) works for **both** regular and jagged 2D arrays, so it's the most general solution.