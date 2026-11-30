---
notion_page_id: 3f5db6aa-17a8-81f0-98da-c693cca646d9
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
