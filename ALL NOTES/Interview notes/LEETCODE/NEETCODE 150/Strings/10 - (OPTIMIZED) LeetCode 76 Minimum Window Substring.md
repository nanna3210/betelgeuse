---
notion_page_id: 3f5db6aa-17a8-8142-be46-f3e0315727dc
---

# LeetCode 76 - Minimum Window Substring (HashMap Approach)

## Problem

Given:

```java
s = "ADOBECODEBANC"
t = "ABC"
```

Find the smallest substring of `s` that contains all characters of `t`.

Output:

```java
"BANC"
```

---

# First Thought Process (Brute Force)

Generate all substrings:

```java
for(int i=0;i<s.length();i++){
    for(int j=i;j<s.length();j++){

        // check if substring contains all chars of t

    }
}
```

For every substring:

1. Count characters.
    
2. Compare with t.
    
3. If valid, update minimum length.
    

Problem:

```text
Too many substrings
O(n²)
```

and checking validity repeatedly is expensive.

Need something better.

---

# Key Observation

Suppose:

```java
t = "ABC"
```

Required:

```java
A=1
B=1
C=1
```

As we move through the string, we don't need to restart from every index.

Instead:

```text
Expand a window until it becomes valid.
Then shrink it as much as possible.
```

This is the philosophy.

---

# Philosophy Behind the Solution

There are two kinds of sliding window problems.

## Category 1

Find longest valid window.

Example:

```text
LeetCode 3
LeetCode 424
```

Pattern:

```text
Expand
Invalid?
Shrink
```

Keep maximum answer.

---

## Category 2

Find minimum valid window.

Example:

```text
LeetCode 76
```

Pattern:

```text
Expand
Valid?
Shrink
```

Keep minimum answer.

This problem belongs to Category 2.

---

# Data Structures

## tMap

Stores requirements.

```java
t = "ABC"

tMap =
{
 A=1,
 B=1,
 C=1
}
```

---

## sMap

Stores current window frequencies.

Example:

```java
Window = "ADOBEC"

sMap =
{
 A=1,
 D=1,
 O=1,
 B=1,
 E=1,
 C=1
}
```

---

# Important Variable

```java
int count = t.length();
```

Meaning:

```text
How many required characters are still missing?
```

Example:

```java
t = "ABC"

count = 3
```

Need:

```text
A
B
C
```

---

# Window Expansion Logic

When a character enters:

```java
char ch = s.charAt(right);

sMap.put(ch,
         sMap.getOrDefault(ch,0)+1);
```

---

If character is needed:

```java
if(tMap.containsKey(ch)
   && sMap.get(ch) <= tMap.get(ch))
{
    count--;
}
```

Why?

Suppose:

```java
Need:
A = 1
```

First A:

```java
sMap[A]=1
```

```java
1 <= 1
```

True

So:

```java
count--
```

Requirement satisfied.

---

Second A:

```java
sMap[A]=2
```

```java
2 <= 1
```

False

No decrement.

Because requirement was already satisfied.

---

# When Is Window Valid?

When:

```java
count == 0
```

Meaning:

```text
Every required character has been found.
```

---

# Shrinking Logic

Once valid:

```java
while(count == 0)
```

we try to make the window smaller.

Because the goal is:

```text
Minimum Window
```

---

Remove left character:

```java
char leftChar = s.charAt(left);

sMap.put(leftChar,
         smap.get(leftChar)-1);
```

---

Check if requirement breaks:

```java
if(tMap.containsKey(leftChar)
   && sMap.get(leftChar)
      < tMap.get(leftChar))
{
    count++;
}
```

Meaning:

```text
We removed a necessary character.
```

Window becomes invalid.

Stop shrinking.

---

# Complete Algorithm

Step 1:

Build tMap.

Step 2:

Expand right pointer.

Step 3:

Update sMap.

Step 4:

Decrease count whenever a needed character is found.

Step 5:

When count becomes 0:

```text
Window is valid
```

Step 6:

Shrink left pointer.

Step 7:

Record minimum answer.

Repeat.

---

# Code

```java
private static String minWindow(String s, String t) {

    HashMap<Character,Integer> tMap = new HashMap<>();

    for(char c : t.toCharArray()){
        tMap.put(c,
                tMap.getOrDefault(c,0)+1);
    }

    HashMap<Character,Integer> sMap = new HashMap<>();

    int left = 0;

    int count = t.length();

    int minLen = Integer.MAX_VALUE;

    String ans = "";

    for(int right=0; right<s.length(); right++){

        char ch = s.charAt(right);

        sMap.put(ch,
                sMap.getOrDefault(ch,0)+1);

        if(tMap.containsKey(ch)
           && sMap.get(ch) <= tMap.get(ch))
        {
            count--;
        }

        while(count == 0){

            if(right-left+1 < minLen){

                minLen = right-left+1;

                ans = s.substring(left,right+1);
            }

            char leftChar = s.charAt(left);

            sMap.put(leftChar,
                    sMap.get(leftChar)-1);

            if(tMap.containsKey(leftChar)
               && sMap.get(leftChar)
                  < tMap.get(leftChar))
            {
                count++;
            }

            left++;
        }
    }

    return ans;
}
```

---

# Dry Run

Input:

```java
s = "ADOBECODEBANC"
t = "ABC"
```

Need:

```java
A=1
B=1
C=1
```

count:

```java
3
```

---

right = 0

Character:

```java
A
```

Window:

```java
A
```

count:

```java
2
```

---

right = 3

Character:

```java
B
```

Window:

```java
ADOB
```

count:

```java
1
```

---

right = 5

Character:

```java
C
```

Window:

```java
ADOBEC
```

count:

```java
0
```

Window becomes valid.

Answer:

```java
ADOBEC
```

Length:

```java
6
```

---

Now shrink.

Remove:

```java
A
```

Need A again.

count becomes:

```java
1
```

Window invalid.

Stop shrinking.

---

Continue expanding.

Eventually reach:

```java
BANC
```

count:

```java
0
```

Valid.

Length:

```java
4
```

Smaller than previous answer.

Update answer.

---

Final Answer

```java
BANC
```

---

# Interview One-Liner

Whenever you hear:

```text
Smallest substring containing all required characters
```

Think:

```text
Variable Size Sliding Window
+
Frequency Maps
+
Expand until Valid
+
Shrink while Valid
+
Keep Minimum Answer
```

Time Complexity:

O(n)

Space Complexity:

O(k)

where k is the number of distinct characters stored in the maps.