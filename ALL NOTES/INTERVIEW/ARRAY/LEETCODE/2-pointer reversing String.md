---
notion_page_id: 3f5db6aa-17a8-8191-a7ab-c915f63f60ab
---
```java 
  
public class NannaPractice {  
    public static String reversingStringWithTwoSum(String s){  
       char[] charArray = s.toCharArray ();  
       int start = 0;  
       int end = charArray.length  - 1;  
       while (start< end){  
          char temp = charArray[ start ];  
          charArray[ start ] = charArray[ end ];  
          charArray[ end ] = temp;  
          start++;  
          end--;  
       }       StringBuilder string = new StringBuilder ();  
       return new String ( charArray );  
    }  
          
public static void main ( String[] args ) {  
       String s = "nanna Dash";  
       String s1 = reversingStringWithTwoSum ( s );  
       System.out.println (s1);  
    }  
       }
```

```java
  
public class NannaPractice {  
    public static String reversingStringWithTwoSum(String s){  
       StringBuilder reversed = new StringBuilder ();  
       for ( int i = s.length ()-1 ; i >=0  ; i-- ) {  
          reversed.append ( s.charAt ( i ) );  
       }       return reversed.toString ();  
       }  
          
public static void main ( String[] args ) {  
       String s = "nanna Dash";  
       String s1 = reversingStringWithTwoSum ( s );  
       System.out.println (s1);  
    }  
       }
```