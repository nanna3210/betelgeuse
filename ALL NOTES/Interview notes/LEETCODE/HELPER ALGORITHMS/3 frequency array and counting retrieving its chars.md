---
notion_page_id: 3f5db6aa-17a8-8145-ac45-c4f1b7a93195
---
```java 
public static void main(String[] args) {  
    String s = "ABSASDBNDNSJFHTRYW";  
    int[] freq = new int[ 26 ];  
    char[] charArray = s.toCharArray ();  
    int maxFreqEncy = 0;  
    int maxChar = 'A';  
    for ( int i = 0 ; i < charArray.length ; i++ ) {  
       char c = s.charAt ( i );  
       freq[ c - 'A' ]++;  
       maxFreqEncy = Math.max ( freq[ c - 'A' ] , maxFreqEncy );  
           }  
    System.out.println ( Arrays.toString (freq));  
          
  
  
}  
  O/P : [2, 2, 0, 2, 0, 1, 0, 1, 0, 1, 0, 0, 0, 2, 0, 0, 0, 1, 3, 1, 0, 0, 1, 0, 1, 0]

```

If you want to see **which character corresponds to each frequency**, loop through the `freq` array and convert the index back to a character.

```java 
for (int i = 0; i < freq.length; i++) {
    char ch = (char) (i + 'A');
    System.out.println(ch + " -> " + freq[i]);
}
```

Let's zoom into exactly this line:

```java
char ch = (char)(i + 'A');
```

Suppose:

```java
int i = 18;
```

### Step 1: Java sees `'A'` as a number

```java
'A' = 65
```

So Java evaluates:

```java
i + 'A'
```

as

```java
18 + 65
```

Result:

```java
83
```

---

### Step 2: Cast 83 back to a character

```java
(char)83
```

ASCII/Unicode value 83 corresponds to:

```java
'S'
```

So:

```java
char ch = (char)(18 + 'A');
```

becomes

```java
char ch = (char)83;
```

becomes

```java
char ch = 'S';
```

---

## Another Example

### i = 0

```java
char ch = (char)(0 + 'A');
```

↓

```java
char ch = (char)(0 + 65);
```

↓

```java
char ch = (char)65;
```

↓

```java
'A'
```

---

### i = 1

```java
char ch = (char)(1 + 'A');
```

↓

```java
char ch = (char)66;
```

↓

```java
'B'
```

---

### i = 25

```java
char ch = (char)(25 + 'A');
```

↓

```java
char ch = (char)90;
```

↓

```java
'Z'
```

---

## Visual Mapping

|i|Calculation|Character|
|---|---|---|
|0|65 + 0 = 65|A|
|1|65 + 1 = 66|B|
|2|65 + 2 = 67|C|
|3|65 + 3 = 68|D|
|...|...|...|
|18|65 + 18 = 83|S|
|25|65 + 25 = 90|Z|

---

## Why do we add `'A'`?

Because your frequency array is indexed like this:

```text
Index : 0  1  2  3 ... 18 ... 25
Char  : A  B  C  D ...  S ... Z
```

To convert:

```java
0  -> A
1  -> B
18 -> S
25 -> Z
```

you add the starting character (`'A'`).

---

## The Reverse Operation

When counting:

```java
freq[c - 'A']++;
```

For `'S'`:

```java
'S' - 'A'
83  - 65
= 18
```

When printing:

```java
(char)(18 + 'A')
```

```java
18 + 65
= 83
= 'S'
```

So these are exact opposites:

```java
c - 'A'          // Character -> Index
(char)(i + 'A') // Index -> Character
```

This is why frequency-array problems work so efficiently without using a `HashMap`.