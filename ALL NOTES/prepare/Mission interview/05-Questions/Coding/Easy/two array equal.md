---
notion_page_id: 3f5db6aa-17a8-8134-a2e0-d6a92a2a6d5b
---
```java
  
int[] arrayOne = {2, 5, 1, 7, 4};  
  
int[] arrayTwo = {2, 5, 1, 7, 4};  
boolean equals = Arrays.equals ( arrayTwo , arrayOne );  
System.out.println (equals);
```
# using for loop
```java 
  
int[] arrayOne = {2, 5, 1, 7, 4};  
int[] arrayTwo = {2, 5, 1, 7, 4};  
boolean isEquals = true;  
for ( int i = 0 ; i <arrayTwo.length  ; i++ ) {  
    if ( arrayOne[i] != arrayTwo[i] ){  
       isEquals = false;  
    }  
}  
System.out.println (isEquals);
```

# using deepEquals
```java 
  
String[][] s1 = { {"java", "swings", "j2ee" }, { "struts", "jsp", "hibernate"} };  
  
String[][] s2 = { {"java", "swings", "j2ee" }, { "struts", "jsp", "hibernate"} };  
  
boolean b = Arrays.deepEquals ( s1 , s2 );  
System.out.println (b);
```

```java 

  
String[][] s1 = { {"java", "swings", "j2ee" }, { "struts", "jsp", "hibernate"} };  
  
String[][] s2 = { {"java", "swings", "j2ee" }, { "struts", "jsp", "hibernate"} };  
  
boolean b = IntStream.range ( 0 , s1.length ).allMatch ( i -> IntStream.range ( 0 , s1[ i ].length ).allMatch ( j -> s1[ i ][ j ].equals ( s2[ i ][ j ] ) ) );  
System.out.println (b);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

