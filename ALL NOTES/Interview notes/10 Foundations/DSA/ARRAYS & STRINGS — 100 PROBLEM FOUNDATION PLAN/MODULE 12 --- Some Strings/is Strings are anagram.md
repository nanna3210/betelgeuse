---
notion_page_id: 3f5db6aa-17a8-8121-940e-d86a38b365fa
---
# My Approach 
```java 
  
    public static void main(String[] args) {  
       boolean anagram = isAnagram ( "Mother In Law" , "Hitler Woman" );  
       System.out.println (anagram);  
    }  
    private static boolean  isAnagram ( String s1 , String s2 ) {  
       String spaceremoveds1         = s1.replaceAll ( "\\s" , "" ).toLowerCase ();  
       String spaceremoveds2         = s2.replaceAll ( "\\s" , "" ).toLowerCase ();  
       char[] charArray1 = spaceremoveds2.toCharArray ();  
       char[] charArray = spaceremoveds1.toCharArray ();  
       if ( charArray.length != charArray1.length ) {  
          return false;  
       }       else {  
          Arrays.sort (charArray);  
          Arrays.sort (charArray1);  
       }       return Arrays.equals ( charArray , charArray1 );  
    }  
}
```


# using  hashmap
```java 
public static void main(String[] args) {  
    boolean anagram = isAnagram ( "Mother In Law" , "Hitler Woman" );  
    System.out.println (anagram);  
}  
  
private static boolean  isAnagram ( String s1 , String s2 ) {  
    HashMap < Character, Integer > freqmap = new HashMap <> ();  
    for ( Character ch : s1.toCharArray () ) {  
       freqmap.put ( ch , freqmap.getOrDefault ( ch , 0 ) + 1 );  
    }    for ( Character ch : s1.toCharArray () ) {  
       freqmap.put ( ch , freqmap.getOrDefault ( ch , 0 ) - 1 );  
    }    Collection < Integer > values = freqmap.values ();  
    for ( int val : values ) {  
       if ( val != 0 ) {  
          return false;  
       }  
    }  
    return true;  
}
```
