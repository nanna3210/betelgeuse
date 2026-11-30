---
notion_page_id: 3f5db6aa-17a8-81fc-b6ad-e4da72ef131e
---
```java 
int number = 23429;  
int sum = 0;  
while(number !=0){  
    int remainder = number % 10;  
    number = number / 10;  
    sum = sum + remainder;  
}  
System.out.println (sum);
```
# using Stream api 
```java
int number = 23429;  
Function<Integer, Integer> numMap  =x -> {  
    char c = ( char ) x.intValue ();  
    int  numericValue = Character.getNumericValue ( c );  
    return Integer.valueOf ( numericValue );  
};  
int sum = String.valueOf ( number ).chars ().boxed ().map ( numMap ).mapToInt ( x -> x.intValue () ).sum ();  
System.out.println (sum);
```
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

