---
notion_page_id: 3f5db6aa-17a8-8102-9067-f806e5ab2bcf
---
*Integer[] array1 = {1, 5, 6, 9}; 
Integer[] array2 = {34, 25, 55, 56, 67, 78, 47, 28};
```java 
	  
Integer[] array1 = {1, 5, 6, 9};  
Integer[] array2 = {34, 25, 55, 56, 67, 78, 47, 28};  
List < Integer > list = Stream.concat ( Arrays.stream ( array2 ) , Arrays.stream ( array1 ) ).toList ();  
System.out.println (list);


```
**merge two arrays sort them and remove duplicates**
```java 
  
Integer[] array1 = {1, 5, 6, 9};  
Integer[] array2 = {34, 25, 55, 56, 67, 78, 47, 28};  
Integer[] array  = Stream.concat ( Arrays.stream ( array2 ) , Arrays.stream ( array1 ) ).distinct ().sorted ().toArray ( Integer[]::new );  
System.out.println (Arrays.toString ( array ));
```
