---
notion_page_id: 3f5db6aa-17a8-8116-8975-d3fa63e1af61
---
Let's start with **your code only** and understand exactly what it does.

```java
String s = "ABSASDBNDNSJFHTRYW";

int[] freq = new int[26];

char[] charArray = s.toCharArray();

for (int i = 0; i < charArray.length; i++) {

    char c = s.charAt(i);

    freq[c - 'A']++;
}

System.out.println(Arrays.toString(freq));
```

# What is this code?

This is a **Character Frequency Counting Algorithm** using an array.

It counts how many times each uppercase letter (`A-Z`) appears in the string.

---

# Step 1: Create Frequency Array

```java
int[] freq = new int[26];
```

Creates an array like:

```java
[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
```

Each index represents a letter:

|Index|Letter|
|---|---|
|0|A|
|1|B|
|2|C|
|3|D|
|...|...|
|25|Z|

---

# Step 2: Traverse String

First character:

```java
'A'
```

Calculate:

```java
'A' - 'A'
```

Result:

```java
0
```

So:

```java
freq[0]++;
```

Array becomes:

```java
[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
```

---

Second character:

```java
'B'
```

Calculate:

```java
'B' - 'A'
```

Result:

```java
1
```

So:

```java
freq[1]++;
```

Array:

```java
[1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
```

---

Third character:

```java
'S'
```

Calculate:

```java
'S' - 'A'
```

ASCII:

```java
83 - 65 = 18
```

So:

```java
freq[18]++;
```

---

# What does the final array mean?

Suppose output is:

```java
[2,2,0,2,0,1,0,1,0,1,0,0,0,2,0,0,0,1,3,1,0,0,1,0,1,0]
```

Interpretation:

|Index|Letter|Count|
|---|---|---|
|0|A|2|
|1|B|2|
|3|D|2|
|5|F|1|
|18|S|3|
|24|Y|1|

etc.

---

# Time Complexity

```text
O(n)
```

because you visit each character once.

---

# Space Complexity

```text
O(1)
```

because the array size is always 26.

---

# Interview Answer

**What is this algorithm?**

> This is a frequency counting technique using an array. It maps each uppercase character A-Z to an index from 0-25 using `c - 'A'` and stores the occurrence count of each character. It is commonly used in anagram problems, character counting, sliding window problems, and hashing-based string questions.

One small improvement:

```java
char c = charArray[i];
```

instead of

```java
char c = s.charAt(i);
```

because you already created `charArray`.

```java
for (int i = 0; i < charArray.length; i++) {
    char c = charArray[i];
    freq[c - 'A']++;
}
```

This avoids repeatedly calling `charAt()`.

## counting frequency and max occured char 
```java
  
public class Main {  
    public static void main(String[] args) {  
       String s = "ABSASDBNDNSJFHTRYW";  
       int[] freq = new int[ 26 ];  
       char[] charArray = s.toCharArray ();  

       for ( int i = 0 ; i < charArray.length ; i++ ) {  
          char c = s.charAt ( i );  
          freq[ c - 'A' ]++;  
 
       }  
       System.out.println ( Arrays.toString (freq));  
       int maxfrequency = 0;  
       char maxChar = ' ';  
       for ( int i = 0 ; i <26   ; i++ ) {  
          if ( freq[ i ] > maxfrequency ) {  
             maxfrequency = freq[i];  
             maxChar = ( char ) ( i + 'A' );  
          }  
       }  
       System.out.println (maxChar + " -> "+ maxfrequency);  
         
    }  
    }
```