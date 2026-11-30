---
notion_page_id: 3f5db6aa-17a8-8143-87be-db385858568e
---
Here are **simple methods to convert a decimal number to binary in Java** 👇

---

## ✅ Method 1: Using Built-in Function (`Integer.toBinaryString()`)

```java
public class DecimalToBinary {
    public static void main(String[] args) {
        int decimal = 25;

        String binary = Integer.toBinaryString(decimal);

        System.out.println("Binary: " + binary); // Output: 11001
    }
}
```

---

## ✅ Method 2: Manual Conversion (Without using built-in methods)

This uses repeated division by 2.

```java
public class DecimalToBinaryManual {
    public static void main(String[] args) {
        int decimal = 25;
        String binary = "";

        while (decimal > 0) {
            int remainder = decimal % 2;
            binary = remainder + binary; // add to front
            decimal = decimal / 2;
        }

        System.out.println("Binary: " + binary);
    }
}
```

---

## ✅ Method 3: Using an array (if you want to store intermediate results)

```java
import java.util.Scanner;

public class DecimalToBinaryArray {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        System.out.print("Enter decimal number: ");
        
        int decimal = sc.nextInt();
        int[] binary = new int[32]; // int has 32 bits
        
        int i = 0;
        while (decimal > 0) {
            binary[i++] = decimal % 2;
            decimal = decimal / 2;
        }

        System.out.print("Binary: ");
        for (int j = i - 1; j >= 0; j--) {
            System.out.print(binary[j]);
        }
    }
}
```

---

### ✅ Example Input & Output

**Input:**

```
25
```

**Output:**

```
Binary: 11001
```

---

### If you want, I can also show how to convert **binary → decimal**, or how to convert using **bitwise operations**.

Just say:  
➡️ _"Show binary to decimal"_ or  
➡️ _"Using bitwise operations"_
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

