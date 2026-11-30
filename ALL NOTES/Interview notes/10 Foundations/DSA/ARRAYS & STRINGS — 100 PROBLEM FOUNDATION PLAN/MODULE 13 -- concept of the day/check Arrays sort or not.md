---
notion_page_id: 3f5db6aa-17a8-8186-82a4-e0d36d29e0c6
---
```java 
String[] s1 = {"java", "swings", "j2ee", "struts", "jsp", "hibernate"};  
  
String[] s2 = {"java", "struts", "j2ee", "hibernate", "swings", "jsp"};  
Arrays.sort ( s1 );  
Arrays.sort ( s2 );  
boolean  equals = Arrays.deepEquals ( s1, s2 );  
System.out.println (equals);
```


# two arrays are equal or not 
```java 
int[] arrayOne = {2, 5, 1, 7, 4};  
  
int[] arrayTwo = {2, 5, 1, 7, 4};  
if ( arrayTwo.length == arrayOne.length ) {  
    for ( int i = 0 ; i <arrayTwo.length -1 ; i++ ) {  
       if ( arrayTwo[ i ] != arrayOne[ i ] ) {  
          break;  
          }  
    }  
       System.out.println ("both are equal ");  
}
```