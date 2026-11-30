---
notion_page_id: 3f5db6aa-17a8-81ad-b372-ee457f0ba17a
---
Write a program that accepts comma-separated strings, sorts the strings in ascending order, and outputs the concatenated string of sorted strings.
```java
public class NannaPractice {  
  
       public static  String getASingleSortedString(String stringWithComma){  
          String[] splittedArray = stringWithComma.split ( "," );  
          Arrays.sort ( splittedArray );  
          StringBuilder resultString = new StringBuilder ();  
          for ( String words : splittedArray ){  
             resultString.append ( words );  
          }          return resultString.toString ();  
       }  
          
      
public static void main ( String[] args ) {  
       String aSingleSortedString = getASingleSortedString ( "banana,apple,kiwi,orange" );  
       System.out.println (aSingleSortedString);  
    }  
    }
```

	USING STREAM 
```java 
public class NannaPractice {  
  
       public static  String getASingleSortedString(String stringWithComma){  
          return  Arrays.stream ( stringWithComma.split ( ", " ) ).sorted ().collect ( Collectors.joining () );  
       }  
             
public static void main ( String[] args ) {  
       String aSingleSortedString = getASingleSortedString ( "banana,apple,kiwi,orange" );  
       System.out.println (aSingleSortedString);  
    }  
    }
```

if in reverse Order 
```java 
  
public class NannaPractice {  
  
       public static  String getASingleSortedString(String stringWithComma){  
          return  Arrays.stream ( stringWithComma.split ( "," ) ).sorted (Comparator.reverseOrder ()).collect ( Collectors.joining () );  
       }  
             
public static void main ( String[] args ) {  
       String aSingleSortedString = getASingleSortedString ( "banana,apple,kiwi,orange" );  
       System.out.println (aSingleSortedString);  
    }  
    }
```

in traditional way 
```java
import java.util.*;

public class NannaPractice {

    public static String getASingleSortedString(String stringWithComma) {
        // Split the input string by comma
        String[] items = stringWithComma.split(",");

        // Sort the array in reverse order using Arrays.sort with a comparator
        Arrays.sort(items, Collections.reverseOrder());

        // Use StringBuilder to concatenate the sorted elements
        StringBuilder result = new StringBuilder();
        for (String item : items) {
            result.append(item);
        }

        return result.toString();
    }

    public static void main(String[] args) {
        String result = getASingleSortedString("banana,apple,kiwi,orange");
        System.out.println(result); // Output: orangekiwibananapple
    }
}

```
```java
public class NannaPractice {  
  
       public static  String getASingleSortedString(String stringWithComma){  
          String[] split = stringWithComma.split ( "," );  
          for ( int i = 0 ; i < split.length -1  ; i++ ) {  
             for ( int j = 0 ; j < split.length -i- 1  ; j++ ) {  
                if(split[j].compareTo ( split[j+1]  )<0){  
                   String temp = split[ j ];  
                   split[ j ] = split[ j + 1 ];  
                   split[ j + 1 ] = temp;  
                }  
             }  
          }  
          String result = "";  
          for ( String splitWord : split ){  
             result += splitWord;  
                       }  
          return result;  
       }  
             
public static void main ( String[] args ) {  
       String aSingleSortedString = getASingleSortedString ( "banana,apple,kiwi,orange" );  
       System.out.println (aSingleSortedString);  
    }  
    }
```