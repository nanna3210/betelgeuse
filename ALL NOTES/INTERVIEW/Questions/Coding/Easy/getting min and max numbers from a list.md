---
notion_page_id: 3f5db6aa-17a8-817b-ad62-d2493f08a4f4
---
**Get the three maximum and three minimum numbers from a given list of integers Write a Java 8 program to get the three maximum and three minimum numbers from a given list of integers

```java 
Integer[] array1 = {1, 5, 6, 9};  
Integer[] array2 = {34, 25, 55, 56, 67, 78, 47, 28};  
Integer[] array  = Stream.concat ( Arrays.stream ( array2 ) , Arrays.stream ( array1 ) ).distinct ().sorted ().toArray ( Integer[]::new );  
System.out.println (Arrays.toString ( array));  
List < Integer > list = Arrays.stream ( array ).sorted ().skip ( array.length - 3 ).toList ();  
List < Integer > listMinimum = Ar
rays.stream ( array ).sorted ().limit ( 3 ).toList ();  
System.out.println (list);  
System.out.println (listMinimum);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

