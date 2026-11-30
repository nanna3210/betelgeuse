---
notion_page_id: 3f5db6aa-17a8-8169-8a4f-cce34868cb70
---
Great idea. These **helper algorithms** are extremely useful in interviews because they become building blocks for Sliding Window, Hashing, String, and Array problems.

Your example is a **frequency count of uppercase English letters**.

```java
String s = "ABSASDBNDNSJFHTRYW";

int[] freq = new int[26];

for (int i = 0; i < s.length(); i++) {
    char c = s.charAt(i);
    freq[c - 'A']++;
    //int index = c -'A';
    //freq[index] = freq[index] + 1; 
}

System.out.println(Arrays.toString(freq));
```

### Why `c - 'A'` works?

```java
'A' -> 65
'B' -> 66
'C' -> 67
```

So:

```java
'A' - 'A' = 0
'B' - 'A' = 1
'C' - 'A' = 2
```

This converts characters into array indices.

---

# 1. Frequency Count (Lowercase)

```java
String s = "banana";

int[] freq = new int[26];

for(char c : s.toCharArray()){
    freq[c - 'a']++;
}
```

### Use cases

- Anagram
    
- Permutation
    
- Character counting
    

---

# 2. Check if Character Exists

Instead of:

```java
Set<Character> set = new HashSet<>();
```

Use:

```java
boolean[] seen = new boolean[26];

for(char c : s.toCharArray()){
    seen[c - 'a'] = true;
}
```

Check:

```java
if(seen['c' - 'a']){
    System.out.println("Present");
}
```

---

# 3. Count Distinct Characters

```java
String s = "banana";

boolean[] seen = new boolean[26];
int count = 0;

for(char c : s.toCharArray()){

    if(!seen[c - 'a']){
        count++;
        seen[c - 'a'] = true;
    }
}

System.out.println(count);
```

Output:

```java
3
```

(a,b,n)

---

# 4. First Non-Repeating Character

```java
String s = "swiss";

int[] freq = new int[26];

for(char c : s.toCharArray()){
    freq[c - 'a']++;
}

for(char c : s.toCharArray()){

    if(freq[c - 'a'] == 1){
        System.out.println(c);
        break;
    }
}
```

Output:

```java
w
```

---

# 5. Check Anagram

```java
String s1 = "listen";
String s2 = "silent";

int[] freq = new int[26];

for(char c : s1.toCharArray()){
    freq[c - 'a']++;
}

for(char c : s2.toCharArray()){
    freq[c - 'a']--;
}

boolean isAnagram = true;

for(int x : freq){

    if(x != 0){
        isAnagram = false;
        break;
    }
}
```

---

# 6. Character With Maximum Frequency

```java
String s = "banana";

int[] freq = new int[26];

for(char c : s.toCharArray()){
    freq[c - 'a']++;
}

int maxFreq = 0;
char answer = ' ';

for(int i = 0; i < 26; i++){

    if(freq[i] > maxFreq){

        maxFreq = freq[i];
        answer = (char)(i + 'a');
    }
}

System.out.println(answer);
```

Output:

```java
a
```

---

# 7. Prefix Sum Helper

Very common in Arrays.

```java
int[] arr = {2,4,6,8};

int[] prefix = new int[arr.length];

prefix[0] = arr[0];

for(int i = 1; i < arr.length; i++){
    prefix[i] = prefix[i - 1] + arr[i];
}
```

Result:

```java
[2,6,12,20]
```

---

# 8. Two-Pointer Palindrome Check

```java
private static boolean isPalindrome(String s){

    int left = 0;
    int right = s.length() - 1;

    while(left < right){

        if(s.charAt(left) != s.charAt(right)){
            return false;
        }

        left++;
        right--;
    }

    return true;
}
```

---

# 9. Reverse String Using Two Pointers

```java
char[] arr = s.toCharArray();

int left = 0;
int right = arr.length - 1;

while(left < right){

    char temp = arr[left];
    arr[left] = arr[right];
    arr[right] = temp;

    left++;
    right--;
}
```

---

# 10. Sliding Window Frequency Template

Used in:

- Longest Repeating Character Replacement
    
- Permutation in String
    
- Minimum Window Substring
    

```java
int[] freq = new int[26];

int left = 0;

for(int right = 0; right < s.length(); right++){

    freq[s.charAt(right) - 'A']++;

    while(condition){

        freq[s.charAt(left) - 'A']--;
        left++;
    }
}
```

---

# Must-Memorize Interview Helper Patterns

|Pattern|Time|
|---|---|
|Frequency Array|O(n)|
|HashMap Count|O(n)|
|Prefix Sum|O(n)|
|Two Pointer|O(n)|
|Sliding Window|O(n)|
|Fast & Slow Pointer|O(n)|
|Binary Search|O(log n)|
|Monotonic Stack|O(n)|
|BFS|O(V+E)|
|DFS|O(V+E)|

If you're preparing for Java/Spring interviews, the next most valuable helper algorithms to master are:

1. Frequency Array
    
2. HashMap Count Pattern
    
3. Prefix Sum
    
4. Sliding Window Template
    
5. Two Pointer Template
    
6. Fast & Slow Pointer Template
    
7. Binary Search Template
    
8. Monotonic Stack Template
    

These patterns alone solve a huge percentage of common DSA interview questions.