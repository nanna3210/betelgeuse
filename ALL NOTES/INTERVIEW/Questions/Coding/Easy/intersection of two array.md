---
notion_page_id: 3f5db6aa-17a8-81ba-95f3-ee504a6b6152
---
```java 
  
int[] array1 = {1,  2,  3,  4,  5};  
int[] array2 = {4,  5,  6,  7,  8};  
  
Set < Integer > collect = Arrays.stream ( array1 ).boxed ().collect ( Collectors.toSet () );  
Set < Integer > collect1 = Arrays.stream ( array2 ).boxed ().collect ( Collectors.toSet () );  
List < Integer > list = collect1.stream ().filter ( x -> collect.contains ( x ) ).toList ();  
System.out.println (list);
```


```java
  
int[] array1 = {1,  2,  3,  4,  5};  
int[] array2 = {4,  5,  6,  7,  8};  
HashSet set = new HashSet <> ();  
Set < Integer > collect = Arrays.stream ( array1 ).boxed ().collect ( Collectors.toSet () );  
Set < Integer > collect1 = Arrays.stream ( array2 ).boxed ().collect ( Collectors.toSet () );  
List < Integer > list = collect1.stream ().filter ( x -> !collect.add ( x ) ).toList ();  
System.out.println (list);
```
```java
  
int[] array1 = {1,  2,  3,  4,  5};  
int[] array2 = {4,  5,  6,  7,  8};  
HashSet set = new HashSet <> ();  
IntStream intStream = Arrays.stream ( array1 ).filter ( x -> !set.add ( x ) );  
IntStream intStream1 = Arrays.stream ( array2 ).filter ( x -> !set.add ( x ) );  
IntStream concatenatedStream = IntStream.concat(intStream, intStream1);  
int[] array = concatenatedStream.toArray ();  
System.out.println (Arrays.toString ( array ));
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

