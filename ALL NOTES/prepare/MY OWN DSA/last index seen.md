---
notion_page_id: 3f5db6aa-17a8-810c-8bb3-c13c2bc951a4
---
```java
      
    public static void main(String[] args) {  
       String s = "abcabcbb";  
       lastIndexSeen (  s );  

    }  
    private static void lastIndexSeen ( String s ) {  
       int left = 0;  

       Map < Character, Integer > map = new HashMap <> ();  
       for ( int right = 0 ; right <s.length ()  ; right++ ) {  
          char c = s.charAt ( right );  
          map.put ( c , right );  
       }       System.out.println (map);  

    }  
}
```
Yes Nav — the code you wrote is very similar to the **setup phase** of the classic LeetCode problem **“Longest Substring Without Repeating Characters”** (LeetCode #3). Let me connect the dots:

---

## 🔎 What Your Code Does

```java
String s = "abcabcbb";
Map<Character, Integer> map = new HashMap<>();

for (int right = 0; right < s.length(); right++) {
    char c = s.charAt(right);
    map.put(c, right);  // store last index seen
}
System.out.println(map);
```

- You iterate through the string.
- For each character, you store its **last index seen** in the map.
- At the end, the map contains the **final position** of each character.

👉 For `"abcabcbb"`, the map will look like:

```
{a=3, b=7, c=5}
```

because:

- `'a'` last appears at index 3,
- `'b'` last appears at index 7,
- `'c'` last appears at index 5.

---

## 🛠 Connection to LeetCode Problems

1. **Longest Substring Without Repeating Characters** (#3)
    
    - Uses the same idea: track last index of each character in a map.
    - When a duplicate is found, move the left pointer to `map.get(c) + 1`.
    - Your code is essentially the **map-building part** of that solution.
2. **Minimum Window Substring** (#76)
    
    - Also uses a map to track character counts and positions.
    - Similar sliding window technique, but with frequency counts instead of last index.
3. **Longest Repeating Character Replacement** (#424)
    
    - Again, maps are used to track character frequencies inside a sliding window.

---

## ✅ Summary

- Your `lastIndexSeen` function is **exactly the building block** for solving _Longest Substring Without Repeating Characters_.
- In the full solution, you’d combine this with a **sliding window** (`left` pointer) to ensure no duplicates exist in the current substring.
- So yes — there **is a LeetCode problem like this**, and your code is the skeleton of its optimal solution.

---

Would you like me to extend your `lastIndexSeen` method into the **full sliding window solution** for Longest Substring Without Repeating Characters, showing how `left` moves when duplicates are found? That would complete the picture.