---
notion_page_id: 3f5db6aa-17a8-8154-89cb-e8ba46753c85
---
This is a very common interview question.

## Problem

Input:

```text
I Am Not String
```

Output:

```text
g ni rtS toN mAI
```

Notice:

- Entire string is reversed.
    
- Spaces remain at the same positions.
    

Let's understand the thinking first.

---

# Step 1: Mark Spaces

Input:

```text
I Am Not String
```

Index positions:

```text
0 1 2 3 4 5 6 7 8 9 10 11 12 13 14
I   A m   N o t   S  t  r  i  n  g
```

Spaces are at:

```text
1, 4, 8
```

---

# Step 2: Reverse Only Characters

Ignoring spaces:

```text
IAmNotString
```

Reverse:

```text
gnirtStoNmAI
```

---

# Step 3: Put Spaces Back

Result array:

```text
_ _ _ _ _ _ _ _ _ _ _ _ _ _ _
```

Place spaces first:

```text
_   _ _   _ _ _   _ _ _ _ _ _
```

Now fill remaining positions from:

```text
gnirtStoNmAI
```

Result:

```text
g   n i   r t S   t o N m A I
```

Output:

```text
g ni rtS toNmAI
```

---

# Efficient Two Pointer Solution

### Idea

1. Convert string to char array.
    
2. Create result array.
    
3. Put spaces in same positions.
    
4. Use two pointers:
    
    - `i` from end of original string.
        
    - `j` from beginning of result.
        
5. Copy non-space characters.
    

---

## Code

```java
public class Main {

    public static void main(String[] args) {

        String str = "I Am Not String";

        char[] input = str.toCharArray();
        char[] result = new char[input.length];

        // Preserve spaces
        for (int i = 0; i < input.length; i++) {
            if (input[i] == ' ') {
                result[i] = ' ';
            }
        }

        int j = 0;

        for (int i = input.length - 1; i >= 0; i--) {

            if (input[i] != ' ') {

                while (result[j] == ' ') {
                    j++;
                }

                result[j] = input[i];
                j++;
            }
        }

        System.out.println(new String(result));
    }
}
```

---

# Dry Run

Input:

```text
I Am Not String
```

Result after preserving spaces:

```text
_   _ _   _ _ _   _ _ _ _ _ _
```

Read from end:

```text
g
n
i
r
t
S
t
o
N
m
A
I
```

Fill non-space positions:

```text
g   n i   r t S   t o N m A I
```

Output:

```text
g ni rtS toNmAI
```

---

# Interview Answer

### Brute Force

1. Remove spaces.
    
2. Reverse string.
    
3. Reinsert spaces.
    

**Time:** O(n)  
**Space:** O(n)

### Optimal Approach

1. Store spaces in result array.
    
2. Traverse original string from right to left.
    
3. Fill non-space positions only.
    

**Time:** O(n)  
**Space:** O(n)

### Common Interview Follow-up

**Can we do it in-place?**

Yes, using a two-pointer approach on a character array, but the code becomes more complex. Most interviewers are satisfied with the O(n) solution above because it is clean and efficient.