---
notion_page_id: 3f5db6aa-17a8-810a-a9a6-dc7df9b36516
---

```java 
int numTorotate = 9;  
String str = "abcdef";  
int len = str.length();  
int    i   = numTorotate % len;  
String substring = str.substring ( len - i ) + str.substring ( 0 , len - i );  
System.out.println (substring);
```

# Check if Strings Are Rotations of Each Other
```java
class StringRotationCheck {
    public static boolean isRotation(String s1, String s2) {
        if (s1.length() != s2.length()) {
            return false;
        }
        String concatenated = s1 + s1;
        return concatenated.contains(s2);
    }

    public static void main(String[] args) {
        System.out.println(isRotation("abcd", "cdab")); // true
        System.out.println(isRotation("aab", "aba"));   // true
        System.out.println(isRotation("abcd", "acbd")); // false
    }
}

```

# first non-repeating character** in a string,
```java 
String s = "geeksforgeeks";  
Map < Character, Long > collect =  
       s.chars ().mapToObj ( x -> ( char ) x ).collect ( Collectors.groupingBy ( Function.identity () ,  
             LinkedHashMap::new,  Collectors.counting () ) );  
Character c =  
       collect.entrySet ().stream ().filter ( x -> x.getValue () == 1 ).map ( x -> x.getKey () ).findFirst ().get ();  
System.out.println (c);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

