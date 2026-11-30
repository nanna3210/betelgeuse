---
notion_page_id: 3f5db6aa-17a8-810d-8264-fbf36fe10be7
---
# using Stream 
```java 
  
int[] nanna = { 14 , 0 , 5 , 2 , 0 , 3 , 0 };  
  
Map < Boolean, List < Integer > > collect = Arrays.stream ( nanna ).boxed ().collect ( Collectors.partitioningBy ( x -> x  == 0 ) );  
Stream < Integer >                stream  = collect.get ( true ).stream ();  
Stream < Integer >                stream2  = collect.get ( false ).stream ();  
  
Integer[] array = Stream.concat ( stream2 , stream ).toArray ( Integer[]::new );  
System.out.println (Arrays.toString ( array ));
```


```java
static void main ( String[] args ) {  
    int[] numbers = {0, 1, 0, 3, 12};  
    int result[] = new int[ numbers.length ];  
    int counter = 0;  
    for ( int i = 0 ; i <numbers.length  ; i++ ) {  
       if ( numbers[ i ] != 0 ) {  
          result[counter] = numbers[ i ];  
          counter++;       }  
    }  
    System.out.println ( Arrays.toString ( result ) );  
    }
```

# without creating a space 

```java
    int[] numbers = {0, 1, 0, 3, 12};  

       int nonZeroIndex = 0;  
       for ( int i = 0 ; i <numbers.length  ; i++ ) {  
          if ( numbers[ i ] != 0 ) {  
             numbers[nonZeroIndex] = numbers[ i ];  
             nonZeroIndex++;          }  
       }  
       for ( int i = nonZeroIndex ; i <numbers.length  ; i++ ) {  
          numbers[ i ] = 0;  
       }  
       System.out.println ( Arrays.toString ( numbers ) );  
       }
```