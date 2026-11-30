---
notion_page_id: 3f5db6aa-17a8-8196-b8bf-db32f44c54b1
---
Perfect. Let's approach **LeetCode 242 - Valid Anagram** the way an interviewer expects.

# Step 1: Understand the Problem

Given:

```java
s = "anagram"
t = "nagaram"
```

Return:

```java
true
```

because both strings contain exactly the same characters with the same frequencies.

---

## Example 2

```java
s = "rat"
t = "car"
```

Return:

```java
false
```

because:

```text
rat -> r,a,t
car -> c,a,r
```

`t` is missing `t` and has an extra `c`.

---

# First Question to Ask

Can two strings be anagrams if lengths are different?

Example:

```java
s = "abc"
t = "ab"
```

No.

So first check:

```java
if(s.length() != t.length()){
    return false;
}
```

---

# Brute Force Thinking

Imagine:

```java
s = "cat"
t = "tac"
```

Take first character from `s`.

```text
c
```

Search entire `t`.

```text
t a c
    ↑
```

Found.

Mark it used.

---

Now search:

```text
a
```

inside remaining characters.

Found.

Mark used.

---

Now search:

```text
t
```

Found.

All matched.

Return:

```java
true
```

---

# Brute Force Code

```java
public boolean isAnagram(String s, String t) {

    if(s.length() != t.length()){
        return false;
    }

    char[] arr = t.toCharArray();

    for(int i=0;i<s.length();i++){

        boolean found = false;

        for(int j=0;j<arr.length;j++){

            if(s.charAt(i) == arr[j]){

                found = true;

                arr[j] = '#';

                break;
            }
        }

        if(!found){
            return false;
        }
    }

    return true;
}
```

---

# Complexity

```text
Outer Loop = n
Inner Loop = n

Time = O(n²)
```

Not great.

---

# How Do We Optimize?

Ask yourself:

> What actually makes two strings anagrams?

Not order.

Not position.

Only frequency.

Example:

```java
anagram
nagaram
```

Both have:

```text
a = 3
n = 1
g = 1
r = 1
m = 1
```

So instead of matching characters one by one:

```text
Compare frequencies
```

---

# HashMap Approach

Create:

```java
HashMap<Character,Integer> smap
HashMap<Character,Integer> tmap
```

Count frequencies.

---

For:

```java
s = "anagram"
```

smap:

```text
a=3
n=1
g=1
r=1
m=1
```

---

For:

```java
t = "nagaram"
```

tmap:

```text
a=3
n=1
g=1
r=1
m=1
```

Now compare maps.

If equal:

```java
return true;
```

Else:

```java
return false;
```

---

# HashMap Code

```java
public boolean isAnagram(String s, String t) {

    if(s.length() != t.length()){
        return false;
    }

    HashMap<Character,Integer> smap = new HashMap<>();
    HashMap<Character,Integer> tmap = new HashMap<>();

    for(char c : s.toCharArray()){
        smap.put(c,
                smap.getOrDefault(c,0)+1);
    }

    for(char c : t.toCharArray()){
        tmap.put(c,
                tmap.getOrDefault(c,0)+1);
    }

    return smap.equals(tmap);
}
```

---

# Better Thinking

Do we really need two maps?

Suppose:

```java
s = "anagram"
t = "nagaram"
```

Build one map from `s`.

```text
a=3
n=1
g=1
r=1
m=1
```

Then process `t`.

Whenever a character appears:

```java
frequency--
```

At the end:

```text
all frequencies should become zero
```

---

# One HashMap Approach

```java
public boolean isAnagram(String s, String t) {

    if(s.length() != t.length()){
        return false;
    }

    HashMap<Character,Integer> map = new HashMap<>();

    for(char c : s.toCharArray()){
        map.put(c,
                map.getOrDefault(c,0)+1);
    }

    for(char c : t.toCharArray()){

        if(!map.containsKey(c)){
            return false;
        }

        map.put(c,map.get(c)-1);

        if(map.get(c) == 0){
            map.remove(c);
        }
    }

    return map.isEmpty();
}
```

---

# Best Solution (Frequency Array)

Since problem contains only lowercase English letters:

```text
a-z
```

Use:

```java
int[] freq = new int[26];
```

---

Build using `s`:

```java
freq[c-'a']++;
```

Consume using `t`:

```java
freq[c-'a']--;
```

At the end every position should be:

```java
0
```

---

# Optimal Code

```java
public boolean isAnagram(String s, String t) {

    if(s.length() != t.length()){
        return false;
    }

    int[] freq = new int[26];

    for(char c : s.toCharArray()){
        freq[c-'a']++;
    }

    for(char c : t.toCharArray()){
        freq[c-'a']--;
    }

    for(int count : freq){

        if(count != 0){
            return false;
        }
    }

    return true;
}
```

---

# Interview Flow

When asked Valid Anagram:

```text
Step 1:
Brute Force
Search every character in other string
O(n²)

Step 2:
Two HashMaps
Store frequencies
O(n)

Step 3:
One HashMap
Increment using s
Decrement using t
O(n)

Step 4:
Frequency Array (Best)
O(n) time
O(1) space
```

### Pattern to Remember

Whenever the question says:

```text
Same characters?
Same occurrences?
Character frequencies matter?
```

Think:

```text
Frequency Map / Frequency Array
```

This pattern appears repeatedly in string problems and is one of the most common interview patterns.